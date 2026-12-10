from datetime import date, timedelta
from app.extensions import db
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.availability import (
    EmployeeAvailability,
    EmployeeCompOff,
    EmployeeLeave,
    PublicHoliday,
)
from app.models.conflict import RosterChangeHistory
from app.models.employee import Employee
from app.models.process import BrandProcess
from app.models.roster import Roster, RosterEntry, RosterEntryAssignment
from app.services.backup_recommender import recommend_backups
from app.services.operating_calendar import (
    get_active_operating_rule,
    get_public_holiday,
    is_process_operating_on_date,
)
from app.services.roster_validator import validate_roster
from app.services.workload_checker import can_accept_workload, get_employee_max_workload


def create_revision_if_published(roster: Roster, changed_by: str, reason: str) -> tuple[Roster, bool]:
    """
    Preserve historical published rosters by cloning into a new Draft revision
    whenever a modification is requested on a Published roster.
    """
    if roster.status != 'Published':
        return roster, False

    existing_versions = Roster.query.filter_by(
        year=roster.year, month=roster.month, scope=roster.scope, scope_id=roster.scope_id
    ).all()
    next_version = max((r.version for r in existing_versions), default=roster.version) + 1

    revision = Roster(
        name=f'{roster.name.split(" (Rev")[0]} (Rev v{next_version})',
        month=roster.month,
        year=roster.year,
        scope=roster.scope,
        scope_id=roster.scope_id,
        version=next_version,
        parent_roster_id=roster.id,
        status='Draft',
        generated_by=changed_by,
        notes=f'Revision created from Published Roster #{roster.id}: {reason}',
    )
    db.session.add(revision)
    db.session.flush()

    source_entries = RosterEntry.query.filter_by(roster_id=roster.id).all()
    for src in source_entries:
        cloned_entry = RosterEntry(
            roster_id=revision.id,
            employee_id=src.employee_id,
            roster_date=src.roster_date,
            status=src.status,
            shift_name=src.shift_name,
            total_workload=src.total_workload,
            notes=src.notes,
            is_manually_edited=src.is_manually_edited,
        )
        db.session.add(cloned_entry)
        db.session.flush()
        for pa in src.process_assignments:
            db.session.add(
                RosterEntryAssignment(
                    roster_entry_id=cloned_entry.id,
                    brand_process_id=pa.brand_process_id,
                    employee_assignment_id=pa.employee_assignment_id,
                    allocated_workload=pa.allocated_workload,
                    is_backup=pa.is_backup,
                )
            )

    db.session.add(
        RosterChangeHistory(
            roster_id=revision.id,
            change_type='revision_created',
            changed_field='parent_roster_id',
            previous_value=str(roster.id),
            new_value=str(revision.id),
            reason=f'Created Draft revision from Published Roster #{roster.id}: {reason}',
            changed_by=changed_by,
        )
    )
    db.session.flush()
    return revision, True


def _daterange(start_date: date, end_date: date) -> list[date]:
    days = (end_date - start_date).days
    return [start_date + timedelta(days=i) for i in range(days + 1)]


def analyze_and_apply_change_impact(
    roster: Roster,
    employee_id: int,
    start_date: date,
    end_date: date,
    unavailability_type: str = 'leave',
    leave_type: str = 'Emergency Leave',
    reason: str = 'Unexpected employee unavailability',
    apply_changes: bool = True,
    changed_by: str = 'Operations Manager',
) -> dict:
    """
    Mandatory Change Impact Management engine:
    1. Optionally creates a controlled Draft revision if roster is Published.
    2. Records the approved leave / comp-off / unavailability in PostgreSQL.
    3. Updates ONLY the affected employee's entries on affected dates (preserving unaffected schedules).
    4. Identifies affected brands & processes, checks remaining team coverage,
       calculates gaps, and generates backup recommendations.
    5. Revalidates the updated roster.
    """
    employee = Employee.query.get(employee_id)
    if not employee:
        raise ValueError('Employee not found.')
    if end_date < start_date:
        raise ValueError('End date cannot be earlier than start date.')

    target_dates = _daterange(start_date, end_date)
    revision_created = False
    original_roster_id = roster.id
    working_roster = roster

    if apply_changes:
        working_roster, revision_created = create_revision_if_published(
            roster, changed_by=changed_by, reason=f'Change impact for {employee.name}: {reason}'
        )

        # Record the unavailability in PostgreSQL
        if unavailability_type == 'leave':
            db.session.add(
                EmployeeLeave(
                    employee_id=employee.id,
                    leave_type=leave_type,
                    start_date=start_date,
                    end_date=end_date,
                    reason=reason,
                    status='Approved',
                )
            )
            new_entry_status = 'Leave'
        elif unavailability_type == 'comp_off':
            for d in target_dates:
                db.session.add(
                    EmployeeCompOff(
                        employee_id=employee.id,
                        comp_off_date=d,
                        reason=reason,
                        status='Approved',
                    )
                )
            new_entry_status = 'Comp-Off'
        else:
            for d in target_dates:
                existing_ov = EmployeeAvailability.query.filter_by(employee_id=employee.id, date=d).first()
                if existing_ov:
                    existing_ov.is_available = False
                    existing_ov.availability_type = 'unavailable'
                    existing_ov.reason = reason
                else:
                    db.session.add(
                        EmployeeAvailability(
                            employee_id=employee.id,
                            date=d,
                            is_available=False,
                            availability_type='unavailable',
                            reason=reason,
                        )
                    )
            new_entry_status = 'Unavailable'
        db.session.flush()
    else:
        new_entry_status = (
            'Leave' if unavailability_type == 'leave' else 'Comp-Off' if unavailability_type == 'comp_off' else 'Unavailable'
        )

    operating_rules = OperatingRule.query.filter_by(status='active').all()
    public_holidays = PublicHoliday.query.filter_by(status='active').all()

    affected_bp_dates: list[tuple[date, BrandProcess]] = []
    affected_brands_map: dict[int, dict] = {}
    affected_processes_map: dict[int, dict] = {}
    affected_entry_ids = []

    for d in target_dates:
        entry = RosterEntry.query.filter_by(
            roster_id=working_roster.id, employee_id=employee.id, roster_date=d
        ).first()
        if not entry:
            continue

        prev_status = entry.status
        had_assignments = list(entry.process_assignments)
        for pa in had_assignments:
            if pa.brand_process:
                affected_bp_dates.append((d, pa.brand_process))
                if pa.brand_process.brand:
                    affected_brands_map[pa.brand_process.brand_id] = {
                        'id': pa.brand_process.brand_id,
                        'name': pa.brand_process.brand.name,
                    }
                if pa.brand_process.process:
                    affected_processes_map[pa.brand_process.process_id] = {
                        'id': pa.brand_process.process_id,
                        'name': pa.brand_process.process.name,
                    }

        if apply_changes:
            affected_entry_ids.append(entry.id)
            RosterEntryAssignment.query.filter_by(roster_entry_id=entry.id).delete(synchronize_session=False)
            entry.status = new_entry_status
            entry.total_workload = 0
            entry.notes = reason
            entry.is_manually_edited = True
            db.session.add(
                RosterChangeHistory(
                    roster_id=working_roster.id,
                    roster_entry_id=entry.id,
                    employee_id=employee.id,
                    change_type='leave_impact',
                    changed_field='status',
                    previous_value=prev_status,
                    new_value=new_entry_status,
                    reason=reason,
                    changed_by=changed_by,
                )
            )
    db.session.flush()
    db.session.expire_all()

    # Evaluate remaining coverage and backup options for each impacted (date, brand_process)
    impact_items = []
    seen_pairs = set()
    covered_by_remaining = 0
    resolvable_with_backup = 0
    unresolved_gaps = 0

    for d, bp in affected_bp_dates:
        if (d, bp.id) in seen_pairs:
            continue
        seen_pairs.add((d, bp.id))

        holiday = get_public_holiday(public_holidays, d)
        rule = get_active_operating_rule(operating_rules, bp.id, d)
        is_op, required, _ = is_process_operating_on_date(rule, d, holiday)

        # Count remaining working employees assigned to this bp on d
        day_entries = RosterEntry.query.filter_by(
            roster_id=working_roster.id, roster_date=d, status='Working'
        ).all()
        remaining_emp_names = []
        remaining_emp_ids = set()
        for e in day_entries:
            if not apply_changes and e.employee_id == employee.id:
                continue
            if any(pa.brand_process_id == bp.id for pa in e.process_assignments):
                remaining_emp_ids.add(e.employee_id)
                if e.employee:
                    remaining_emp_names.append(e.employee.name)

        remaining_count = len(remaining_emp_ids)
        missing = max(0, required - remaining_count) if is_op else 0

        backups_info = recommend_backups(
            roster=working_roster,
            target_date=d,
            brand_process_id=bp.id,
            exclude_employee_ids={employee.id} | remaining_emp_ids,
        )
        eligible_backups = backups_info['eligible_backups']

        if missing == 0:
            status_flag = 'COVERED_BY_REMAINING_TEAM'
            covered_by_remaining += 1
        elif len(eligible_backups) >= missing:
            status_flag = 'BACKUP_AVAILABLE'
            resolvable_with_backup += 1
        else:
            status_flag = 'UNRESOLVED_COVERAGE_GAP'
            unresolved_gaps += 1

        impact_items.append(
            {
                'date': d.isoformat(),
                'brand_process_id': bp.id,
                'brand_id': bp.brand_id,
                'brand_name': bp.brand.name if bp.brand else None,
                'process_id': bp.process_id,
                'process_name': bp.process.name if bp.process else None,
                'is_operating': is_op,
                'required_coverage': required,
                'remaining_coverage': remaining_count,
                'remaining_employees': remaining_emp_names,
                'missing_coverage': missing,
                'impact_status': status_flag,
                'eligible_backups': eligible_backups,
                'ineligible_candidates': backups_info['ineligible_candidates'],
            }
        )

    validation_result = None
    if apply_changes:
        validation_result = validate_roster(working_roster, changed_by=changed_by, record_history=True)

    return {
        'original_roster_id': original_roster_id,
        'roster_id': working_roster.id,
        'roster_status': working_roster.status,
        'revision_created': revision_created,
        'applied': apply_changes,
        'employee': {
            'id': employee.id,
            'employee_code': employee.employee_code,
            'name': employee.name,
        },
        'start_date': start_date.isoformat(),
        'end_date': end_date.isoformat(),
        'affected_brands': list(affected_brands_map.values()),
        'affected_processes': list(affected_processes_map.values()),
        'impact_items': impact_items,
        'summary': {
            'total_impacted_brand_processes': len(impact_items),
            'covered_by_remaining_team': covered_by_remaining,
            'resolvable_with_backup': resolvable_with_backup,
            'unresolved_coverage_gaps': unresolved_gaps,
        },
        'validation': validation_result,
    }


def apply_backup_replacement(
    roster: Roster,
    target_date: date,
    brand_process_id: int,
    replacement_employee_id: int,
    reason: str = 'Approved backup replacement',
    changed_by: str = 'Operations Manager',
) -> dict:
    """
    Assign an approved backup replacement employee to (target_date, brand_process_id)
    after verifying eligibility, availability, and capacity. Preserves published rosters via revision.
    """
    working_roster, revision_created = create_revision_if_published(
        roster, changed_by=changed_by, reason=f'Backup replacement on {target_date}: {reason}'
    )

    recommendations = recommend_backups(working_roster, target_date, brand_process_id)
    candidate = next(
        (b for b in recommendations['eligible_backups'] if b['employee_id'] == replacement_employee_id),
        None,
    )
    if candidate is None:
        ineligible = next(
            (b for b in recommendations['ineligible_candidates'] if b['employee_id'] == replacement_employee_id),
            None,
        )
        msg = (
            '; '.join(ineligible['reasons'])
            if ineligible
            else 'Selected employee is not qualified or eligible for this process.'
        )
        raise ValueError(f'Cannot assign backup replacement: {msg}')

    emp = Employee.query.get(replacement_employee_id)
    entry = RosterEntry.query.filter_by(
        roster_id=working_roster.id, employee_id=replacement_employee_id, roster_date=target_date
    ).first()
    if not entry:
        entry = RosterEntry(
            roster_id=working_roster.id,
            employee_id=replacement_employee_id,
            roster_date=target_date,
            status='Working',
            shift_name='Standard Shift',
            total_workload=0,
            is_manually_edited=True,
        )
        db.session.add(entry)
        db.session.flush()

    prev_status = entry.status
    needed_wl = candidate['needed_workload']
    max_wl = get_employee_max_workload(emp)
    if not can_accept_workload(entry.total_workload or 0, needed_wl, max_wl):
        raise ValueError('Workload capacity exceeded for replacement employee.')

    direct_assign = EmployeeAssignment.query.filter_by(
        employee_id=replacement_employee_id, brand_process_id=brand_process_id, status='active'
    ).first()

    entry.status = 'Working'
    entry.total_workload = (entry.total_workload or 0) + needed_wl
    entry.is_manually_edited = True
    entry.notes = f'Backup assignment: {reason}'

    db.session.add(
        RosterEntryAssignment(
            roster_entry_id=entry.id,
            brand_process_id=brand_process_id,
            employee_assignment_id=direct_assign.id if direct_assign else None,
            allocated_workload=needed_wl,
            is_backup=True,
        )
    )
    db.session.add(
        RosterChangeHistory(
            roster_id=working_roster.id,
            roster_entry_id=entry.id,
            employee_id=replacement_employee_id,
            change_type='impact_replacement',
            changed_field='process_assignments',
            previous_value=prev_status,
            new_value=f'Assigned {recommendations["brand_name"]} - {recommendations["process_name"]} (Backup)',
            reason=reason,
            changed_by=changed_by,
        )
    )
    db.session.flush()
    db.session.expire(entry, ['process_assignments'])

    validation = validate_roster(working_roster, changed_by=changed_by, record_history=True)
    return {
        'roster_id': working_roster.id,
        'revision_created': revision_created,
        'entry': entry.to_dict(),
        'validation': validation,
    }
