import csv
import io
from flask import Blueprint, Response, g, jsonify, request
from app.extensions import db
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.availability import PublicHoliday
from app.models.brand import Brand
from app.models.conflict import RosterChangeHistory, RosterConflict
from app.models.employee import Employee
from app.models.pod import Pod
from app.models.process import BrandProcess, Process
from app.models.roster import Roster, RosterEntry, RosterEntryAssignment
from app.models.user import utc_now
from app.services.backup_recommender import recommend_backups
from app.services.change_impact import (
    analyze_and_apply_change_impact,
    apply_backup_replacement,
    create_revision_if_published,
)
from app.services.conflict_detector import get_scoped_brand_processes
from app.services.coverage_checker import calculate_daily_coverage
from app.services.date_generator import get_month_dates
from app.services.roster_generator import generate_monthly_roster
from app.services.roster_validator import validate_roster
from app.sockets.events import broadcast_event
from app.utils.auth import token_required
from app.utils.validators import parse_date, parse_int

rosters_bp = Blueprint('rosters', __name__, url_prefix='/api')


@rosters_bp.route('/rosters', methods=['GET'])
@token_required
def list_rosters():
    month = request.args.get('month')
    year = request.args.get('year')
    status = request.args.get('status')

    query = Roster.query
    if month:
        query = query.filter_by(month=int(month))
    if year:
        query = query.filter_by(year=int(year))
    if status:
        query = query.filter_by(status=status)

    rosters = query.order_by(Roster.year.desc(), Roster.month.desc(), Roster.id.desc()).all()
    return jsonify({'rosters': [r.to_dict(include_summary=True) for r in rosters]}), 200


@rosters_bp.route('/rosters/generate', methods=['POST'])
@token_required
def generate_roster():
    data = request.get_json(silent=True) or {}
    try:
        month = parse_int(data.get('month'), 'month', min_val=1, max_val=12, required=True)
        year = parse_int(data.get('year'), 'year', min_val=2020, max_val=2100, required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    scope = (data.get('scope') or 'company').strip().lower()
    if scope not in ('company', 'pod', 'brand'):
        return jsonify({'error': 'scope must be company, pod, or brand.'}), 400

    scope_id = int(data['scope_id']) if data.get('scope_id') else None
    if scope == 'pod' and (not scope_id or not Pod.query.get(scope_id)):
        return jsonify({'error': 'Valid pod scope_id is required for pod scope.'}), 400
    if scope == 'brand' and (not scope_id or not Brand.query.get(scope_id)):
        return jsonify({'error': 'Valid brand scope_id is required for brand scope.'}), 400

    try:
        roster, validation_summary = generate_monthly_roster(
            year=year,
            month=month,
            scope=scope,
            scope_id=scope_id,
            generated_by=g.current_user.name,
            notes=(data.get('notes') or '').strip() or None,
            name=(data.get('name') or '').strip() or None,
        )
        db.session.commit()
    except Exception as exc:
        db.session.rollback()
        return jsonify({'error': f'Failed to generate roster: {str(exc)}'}), 500

    payload = {'roster': roster.to_dict(include_summary=True), 'validation': validation_summary}
    broadcast_event('roster_generated', payload)
    if validation_summary['hard_conflicts'] > 0 or validation_summary['soft_conflicts'] > 0:
        broadcast_event('conflict_created', {'roster_id': roster.id, 'validation': validation_summary})
    return jsonify(payload), 201


@rosters_bp.route('/rosters/<int:roster_id>', methods=['GET'])
@token_required
def get_roster_detail(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    pod_id = request.args.get('pod_id', type=int)
    brand_id = request.args.get('brand_id', type=int)
    process_id = request.args.get('process_id', type=int)
    employee_id = request.args.get('employee_id', type=int)

    dates = get_month_dates(roster.year, roster.month)
    all_entries = (
        RosterEntry.query.filter_by(roster_id=roster.id)
        .order_by(RosterEntry.employee_id.asc(), RosterEntry.roster_date.asc())
        .all()
    )

    # Filter entries per optional view filters
    filtered_entries = all_entries
    if employee_id:
        filtered_entries = [e for e in filtered_entries if e.employee_id == employee_id]
    if pod_id:
        filtered_entries = [e for e in filtered_entries if e.employee and e.employee.pod_id == pod_id]
    if brand_id:
        # Include entries that have an assignment for this brand OR belong to an employee assigned to this brand
        brand_bp_ids = {bp.id for bp in BrandProcess.query.filter_by(brand_id=brand_id).all()}
        brand_emp_ids = {
            a.employee_id
            for a in EmployeeAssignment.query.filter(
                EmployeeAssignment.brand_process_id.in_(brand_bp_ids),
                EmployeeAssignment.status == 'active',
            ).all()
        } if brand_bp_ids else set()
        filtered_entries = [
            e
            for e in filtered_entries
            if e.employee_id in brand_emp_ids
            or any(pa.brand_process and pa.brand_process.brand_id == brand_id for pa in e.process_assignments)
        ]
    if process_id:
        proc_bp_ids = {bp.id for bp in BrandProcess.query.filter_by(process_id=process_id).all()}
        proc_emp_ids = {
            a.employee_id
            for a in EmployeeAssignment.query.filter(
                EmployeeAssignment.brand_process_id.in_(proc_bp_ids),
                EmployeeAssignment.status == 'active',
            ).all()
        } if proc_bp_ids else set()
        filtered_entries = [
            e
            for e in filtered_entries
            if e.employee_id in proc_emp_ids
            or any(pa.brand_process and pa.brand_process.process_id == process_id for pa in e.process_assignments)
        ]

    # Compute daily coverage matrix
    all_bps = BrandProcess.query.all()
    all_assignments = EmployeeAssignment.query.all()
    all_employees = Employee.query.all()
    scoped_bps = get_scoped_brand_processes(roster, all_bps, all_assignments, all_employees)
    if brand_id:
        scoped_bps = [bp for bp in scoped_bps if bp.brand_id == brand_id]
    if process_id:
        scoped_bps = [bp for bp in scoped_bps if bp.process_id == process_id]

    operating_rules = OperatingRule.query.filter_by(status='active').all()
    public_holidays = PublicHoliday.query.filter_by(status='active').all()
    coverage = calculate_daily_coverage(
        entries=all_entries,
        brand_processes=scoped_bps,
        operating_rules=operating_rules,
        public_holidays=public_holidays,
        dates=dates,
    )

    conflicts = RosterConflict.query.filter_by(roster_id=roster.id).order_by(
        RosterConflict.severity.asc(), RosterConflict.conflict_date.asc(), RosterConflict.id.asc()
    ).all()
    history = (
        RosterChangeHistory.query.filter_by(roster_id=roster.id)
        .order_by(RosterChangeHistory.created_at.desc(), RosterChangeHistory.id.desc())
        .limit(100)
        .all()
    )

    return jsonify(
        {
            'roster': roster.to_dict(include_summary=True),
            'dates': [d.isoformat() for d in dates],
            'entries': [e.to_dict() for e in filtered_entries],
            'coverage': coverage,
            'conflicts': [c.to_dict() for c in conflicts],
            'change_history': [h.to_dict() for h in history],
        }
    ), 200


@rosters_bp.route('/rosters/<int:roster_id>/validate', methods=['POST'])
@token_required
def validate_roster_endpoint(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    result = validate_roster(roster, changed_by=g.current_user.name, record_history=True)
    db.session.commit()

    payload = {'roster': roster.to_dict(include_summary=True), 'validation': result}
    broadcast_event('roster_validated', payload)
    if result['hard_conflicts'] > 0 or result['soft_conflicts'] > 0:
        broadcast_event('conflict_created', {'roster_id': roster.id, 'validation': result})
    return jsonify(payload), 200


@rosters_bp.route('/rosters/<int:roster_id>/entries/<int:entry_id>', methods=['PUT'])
@token_required
def update_roster_entry(roster_id, entry_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    target_entry = RosterEntry.query.filter_by(id=entry_id, roster_id=roster.id).first()
    if not target_entry:
        return jsonify({'error': 'Roster entry not found.'}), 404

    data = request.get_json(silent=True) or {}
    new_status = data.get('status', target_entry.status)
    allowed_statuses = ('Working', 'Weekly Off', 'Leave', 'Comp-Off', 'Public Holiday', 'Unavailable', 'Unassigned')
    if new_status not in allowed_statuses:
        return jsonify({'error': f'Invalid status. Allowed: {", ".join(allowed_statuses)}'}), 400

    reason = (data.get('reason') or 'Manual schedule edit by Operations Manager').strip()
    allow_conflicts = bool(data.get('allow_conflicts', True))

    # Preserve published roster by creating controlled Draft revision if needed
    working_roster, revision_created = create_revision_if_published(
        roster, changed_by=g.current_user.name, reason=reason
    )
    if revision_created:
        entry = RosterEntry.query.filter_by(
            roster_id=working_roster.id,
            employee_id=target_entry.employee_id,
            roster_date=target_entry.roster_date,
        ).first()
    else:
        entry = target_entry

    prev_summary = f'{entry.status} ({len(entry.process_assignments)} assignments, {entry.total_workload}% load)'

    entry.status = new_status
    entry.shift_name = (data.get('shift_name') or entry.shift_name or 'Standard Shift').strip()
    if 'notes' in data:
        entry.notes = (data['notes'] or '').strip() or None
    entry.is_manually_edited = True

    if new_status != 'Working':
        RosterEntryAssignment.query.filter_by(roster_entry_id=entry.id).delete(synchronize_session=False)
        entry.total_workload = 0
    elif 'brand_process_ids' in data:
        bp_ids = [int(x) for x in (data.get('brand_process_ids') or [])]
        RosterEntryAssignment.query.filter_by(roster_entry_id=entry.id).delete(synchronize_session=False)
        db.session.flush()

        total_wl = 0
        emp_assigns = EmployeeAssignment.query.filter_by(employee_id=entry.employee_id, status='active').all()
        assign_map = {a.brand_process_id: a for a in emp_assigns}

        for bp_id in bp_ids:
            bp = BrandProcess.query.get(bp_id)
            if not bp:
                db.session.rollback()
                return jsonify({'error': f'Brand-process {bp_id} not found.'}), 404
            emp_assign = assign_map.get(bp_id)
            wl = emp_assign.allocated_workload if emp_assign else 30
            total_wl += wl
            db.session.add(
                RosterEntryAssignment(
                    roster_entry_id=entry.id,
                    brand_process_id=bp_id,
                    employee_assignment_id=emp_assign.id if emp_assign else None,
                    allocated_workload=wl,
                    is_backup=(emp_assign is None),
                )
            )
        entry.total_workload = total_wl

    new_summary = f'{entry.status} ({entry.total_workload}% load)'
    db.session.add(
        RosterChangeHistory(
            roster_id=working_roster.id,
            roster_entry_id=entry.id,
            employee_id=entry.employee_id,
            change_type='manual_edit',
            changed_field='schedule',
            previous_value=prev_summary,
            new_value=new_summary,
            reason=reason,
            changed_by=g.current_user.name,
        )
    )
    db.session.flush()
    db.session.expire(entry, ['process_assignments'])

    validation = validate_roster(working_roster, changed_by=g.current_user.name, record_history=False)

    if not allow_conflicts and validation['hard_conflicts'] > 0:
        db.session.rollback()
        return jsonify(
            {
                'error': 'Manual edit violates hard scheduling constraints.',
                'validation': validation,
            }
        ), 422

    db.session.commit()
    payload = {
        'roster': working_roster.to_dict(include_summary=True),
        'entry': entry.to_dict(),
        'revision_created': revision_created,
        'validation': validation,
    }
    broadcast_event('roster_updated', payload)
    if validation['hard_conflicts'] > 0 or validation['soft_conflicts'] > 0:
        broadcast_event('conflict_created', {'roster_id': working_roster.id, 'validation': validation})
    return jsonify(payload), 200


@rosters_bp.route('/rosters/<int:roster_id>/publish', methods=['POST'])
@token_required
def publish_roster(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    if roster.status == 'Published':
        return jsonify({'error': 'Roster is already published.'}), 400

    # Always run fresh validation before allowing publish
    validation = validate_roster(roster, changed_by=g.current_user.name, record_history=False)
    if validation['hard_conflicts'] > 0:
        db.session.commit()
        return jsonify(
            {
                'error': (
                    f'Cannot publish roster: {validation["hard_conflicts"]} unresolved hard conflict(s) detected. '
                    'Resolve all hard constraints before publishing.'
                ),
                'validation': validation,
            }
        ), 422

    prev_status = roster.status
    roster.status = 'Published'
    roster.published_at = utc_now()
    db.session.add(
        RosterChangeHistory(
            roster_id=roster.id,
            change_type='published',
            changed_field='status',
            previous_value=prev_status,
            new_value='Published',
            reason=f'Published by {g.current_user.name} with 0 hard conflicts ({validation["soft_conflicts"]} soft warnings).',
            changed_by=g.current_user.name,
        )
    )
    db.session.commit()

    payload = {'roster': roster.to_dict(include_summary=True), 'validation': validation}
    broadcast_event('roster_published', payload)
    return jsonify(payload), 200


@rosters_bp.route('/rosters/<int:roster_id>/conflicts', methods=['GET'])
@token_required
def get_roster_conflicts(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    severity = request.args.get('severity')
    resolution_status = request.args.get('resolution_status')
    conflict_type = request.args.get('conflict_type')

    query = RosterConflict.query.filter_by(roster_id=roster.id)
    if severity:
        query = query.filter_by(severity=severity)
    if resolution_status:
        query = query.filter_by(resolution_status=resolution_status)
    if conflict_type:
        query = query.filter_by(conflict_type=conflict_type)

    conflicts = query.order_by(RosterConflict.severity.asc(), RosterConflict.conflict_date.asc()).all()
    return jsonify({'conflicts': [c.to_dict() for c in conflicts]}), 200


@rosters_bp.route('/rosters/<int:roster_id>/change-impact', methods=['POST'])
@token_required
def change_impact_analysis(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    data = request.get_json(silent=True) or {}
    emp_id = data.get('employee_id')
    if not emp_id:
        return jsonify({'error': 'employee_id is required.'}), 400

    try:
        start_date = parse_date(data.get('start_date') or data.get('date'), 'start_date', required=True)
        end_date = parse_date(data.get('end_date') or start_date.isoformat(), 'end_date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    unavailability_type = (data.get('unavailability_type') or 'leave').strip().lower()
    if unavailability_type not in ('leave', 'comp_off', 'unavailable'):
        return jsonify({'error': 'unavailability_type must be leave, comp_off, or unavailable.'}), 400

    apply_changes = bool(data.get('apply_changes', True))
    leave_type = (data.get('leave_type') or 'Emergency Leave').strip()
    reason = (data.get('reason') or 'Unexpected employee unavailability').strip()

    try:
        report = analyze_and_apply_change_impact(
            roster=roster,
            employee_id=int(emp_id),
            start_date=start_date,
            end_date=end_date,
            unavailability_type=unavailability_type,
            leave_type=leave_type,
            reason=reason,
            apply_changes=apply_changes,
            changed_by=g.current_user.name,
        )
        if apply_changes:
            db.session.commit()
        else:
            db.session.rollback()
    except ValueError as exc:
        db.session.rollback()
        return jsonify({'error': str(exc)}), 400
    except Exception as exc:
        db.session.rollback()
        return jsonify({'error': f'Change impact analysis failed: {str(exc)}'}), 500

    if apply_changes:
        broadcast_event('availability_updated', {'employee_id': int(emp_id)})
        if unavailability_type == 'leave':
            broadcast_event('leave_approved', {'employee_id': int(emp_id)})
        broadcast_event('roster_updated', {'roster_id': report['roster_id']})
        if report.get('validation') and (
            report['validation']['hard_conflicts'] > 0 or report['validation']['soft_conflicts'] > 0
        ):
            broadcast_event('conflict_created', {'roster_id': report['roster_id'], 'validation': report['validation']})

    return jsonify({'impact_report': report}), 200


@rosters_bp.route('/rosters/<int:roster_id>/apply-replacement', methods=['POST'])
@token_required
def apply_replacement(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    data = request.get_json(silent=True) or {}
    bp_id = data.get('brand_process_id')
    replacement_emp_id = data.get('replacement_employee_id')
    if not bp_id or not replacement_emp_id:
        return jsonify({'error': 'brand_process_id and replacement_employee_id are required.'}), 400
    try:
        target_date = parse_date(data.get('date'), 'date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    reason = (data.get('reason') or 'Manager approved backup replacement').strip()

    try:
        result = apply_backup_replacement(
            roster=roster,
            target_date=target_date,
            brand_process_id=int(bp_id),
            replacement_employee_id=int(replacement_emp_id),
            reason=reason,
            changed_by=g.current_user.name,
        )
        db.session.commit()
    except ValueError as exc:
        db.session.rollback()
        return jsonify({'error': str(exc)}), 400

    broadcast_event('roster_updated', {'roster_id': result['roster_id']})
    broadcast_event('roster_validated', {'roster_id': result['roster_id'], 'validation': result['validation']})
    return jsonify(result), 200


@rosters_bp.route('/rosters/<int:roster_id>/backup-recommendations', methods=['GET'])
@token_required
def get_backup_recommendations(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    bp_id = request.args.get('brand_process_id', type=int)
    if not bp_id:
        return jsonify({'error': 'brand_process_id query parameter is required.'}), 400
    try:
        target_date = parse_date(request.args.get('date'), 'date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    try:
        result = recommend_backups(roster=roster, target_date=target_date, brand_process_id=bp_id)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 404

    return jsonify(result), 200


@rosters_bp.route('/export/roster/<int:roster_id>/csv', methods=['GET'])
@token_required
def export_roster_csv(roster_id):
    roster = Roster.query.get(roster_id)
    if not roster:
        return jsonify({'error': 'Roster not found.'}), 404

    view_type = (request.args.get('view_type') or 'company').strip().lower()
    pod_id = request.args.get('pod_id', type=int)
    brand_id = request.args.get('brand_id', type=int)
    process_id = request.args.get('process_id', type=int)
    employee_id = request.args.get('employee_id', type=int)

    entries = (
        RosterEntry.query.filter_by(roster_id=roster.id)
        .order_by(RosterEntry.roster_date.asc(), RosterEntry.employee_id.asc())
        .all()
    )

    if view_type == 'pod' and pod_id:
        entries = [e for e in entries if e.employee and e.employee.pod_id == pod_id]
    elif view_type == 'employee' and employee_id:
        entries = [e for e in entries if e.employee_id == employee_id]
    elif view_type == 'brand' and brand_id:
        entries = [
            e
            for e in entries
            if any(pa.brand_process and pa.brand_process.brand_id == brand_id for pa in e.process_assignments)
            or e.status != 'Working'
        ]
    elif view_type == 'process' and process_id:
        entries = [
            e
            for e in entries
            if any(pa.brand_process and pa.brand_process.process_id == process_id for pa in e.process_assignments)
            or e.status != 'Working'
        ]

    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(
        [
            'Roster ID',
            'Roster Name',
            'Roster Status',
            'Date',
            'Weekday',
            'Employee ID',
            'Employee Name',
            'Pod',
            'Schedule Status',
            'Shift',
            'Workload (%)',
            'Assigned Brands & Processes',
            'Manually Edited',
            'Notes',
        ]
    )

    for e in entries:
        assigns = e.process_assignments
        if brand_id:
            assigns = [a for a in assigns if a.brand_process and a.brand_process.brand_id == brand_id]
        if process_id:
            assigns = [a for a in assigns if a.brand_process and a.brand_process.process_id == process_id]

        # When filtering brand/process CSV, skip Working entries that have zero matching assignments for that brand/process
        if (brand_id or process_id) and e.status == 'Working' and len(assigns) == 0:
            continue

        assign_str = '; '.join(
            f'{a.brand_process.brand.name} - {a.brand_process.process.name} ({a.allocated_workload}%'
            f'{", Backup" if a.is_backup else ""})'
            for a in assigns
            if a.brand_process and a.brand_process.brand and a.brand_process.process
        )
        writer.writerow(
            [
                roster.id,
                roster.name,
                roster.status,
                e.roster_date.isoformat(),
                e.roster_date.strftime('%A'),
                e.employee.employee_code if e.employee else '',
                e.employee.name if e.employee else '',
                e.employee.pod.name if e.employee and e.employee.pod else '',
                e.status,
                e.shift_name,
                e.total_workload,
                assign_str or 'None',
                'Yes' if e.is_manually_edited else 'No',
                e.notes or '',
            ]
        )

    csv_content = output.getvalue()
    filename = f'roster_{roster.year}_{roster.month:02d}_{view_type}.csv'
    return Response(
        csv_content,
        mimetype='text/csv',
        headers={'Content-Disposition': f'attachment; filename={filename}'},
    )
