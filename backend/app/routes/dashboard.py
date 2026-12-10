from datetime import date
from flask import Blueprint, jsonify, request
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.availability import EmployeeLeave, PublicHoliday
from app.models.brand import Brand
from app.models.conflict import RosterChangeHistory, RosterConflict
from app.models.employee import Employee
from app.models.pod import Pod
from app.models.process import BrandProcess, Process
from app.models.roster import Roster, RosterEntry
from app.utils.auth import token_required

dashboard_bp = Blueprint('dashboard', __name__, url_prefix='/api/dashboard')


@dashboard_bp.route('/summary', methods=['GET'])
@token_required
def get_dashboard_summary():
    roster_id = request.args.get('roster_id', type=int)

    employees = Employee.query.all()
    active_employees = [e for e in employees if e.employment_status == 'active']
    inactive_employees = [e for e in employees if e.employment_status != 'active']

    brands = Brand.query.all()
    active_brands = [b for b in brands if b.status == 'active']

    processes = Process.query.all()
    active_processes = [p for p in processes if p.status == 'active']

    pods = Pod.query.all()
    assignments = EmployeeAssignment.query.filter_by(status='active').all()

    # Pick requested roster, or latest roster for current month/year, or overall latest roster
    today = date.today()
    current_roster = None
    if roster_id:
        current_roster = Roster.query.get(roster_id)
    if current_roster is None:
        current_roster = (
            Roster.query.filter_by(month=today.month, year=today.year)
            .order_by(Roster.version.desc(), Roster.id.desc())
            .first()
        )
    if current_roster is None:
        current_roster = Roster.query.order_by(Roster.year.desc(), Roster.month.desc(), Roster.id.desc()).first()

    working_assignments_count = 0
    weekly_offs_count = 0
    approved_leaves_roster_count = 0
    public_holidays_roster_count = 0
    coverage_gaps_count = 0
    total_conflicts_count = 0
    scheduling_alerts = []
    recent_changes = []

    if current_roster:
        entries = RosterEntry.query.filter_by(roster_id=current_roster.id).all()
        working_assignments_count = sum(1 for e in entries if e.status == 'Working')
        weekly_offs_count = sum(1 for e in entries if e.status == 'Weekly Off')
        approved_leaves_roster_count = sum(1 for e in entries if e.status == 'Leave')
        public_holidays_roster_count = sum(1 for e in entries if e.status == 'Public Holiday')

        conflicts = RosterConflict.query.filter_by(roster_id=current_roster.id, resolution_status='Open').all()
        total_conflicts_count = len(conflicts)
        coverage_gaps_count = sum(
            1 for c in conflicts if c.conflict_type in ('NO_AVAILABLE_EMPLOYEES', 'INSUFFICIENT_STAFFING')
        )
        scheduling_alerts = [
            c.to_dict()
            for c in sorted(conflicts, key=lambda x: (0 if x.severity == 'hard' else 1, x.id))[:12]
        ]
        recent_changes = [
            h.to_dict()
            for h in RosterChangeHistory.query.filter_by(roster_id=current_roster.id)
            .order_by(RosterChangeHistory.created_at.desc(), RosterChangeHistory.id.desc())
            .limit(10)
            .all()
        ]
    else:
        recent_changes = [
            h.to_dict()
            for h in RosterChangeHistory.query.order_by(
                RosterChangeHistory.created_at.desc(), RosterChangeHistory.id.desc()
            )
            .limit(10)
            .all()
        ]

    # Global approved leaves & public holidays in DB
    total_approved_leaves_records = EmployeeLeave.query.filter_by(status='Approved').count()
    total_public_holidays_records = PublicHoliday.query.filter_by(status='active').count()

    # Employee distribution by pod
    pod_distribution = []
    for pod in pods:
        pod_emps = [e for e in active_employees if e.pod_id == pod.id]
        pod_distribution.append(
            {
                'pod_id': pod.id,
                'pod_name': pod.name,
                'pod_lead': pod.lead_employee.name if pod.lead_employee else 'Unassigned',
                'employee_count': len(pod_emps),
            }
        )

    # Brand-wise unique employee allocation
    brand_allocation = []
    for b in active_brands:
        bp_ids = {bp.id for bp in b.brand_processes if bp.status == 'active'}
        unique_emps = {a.employee_id for a in assignments if a.brand_process_id in bp_ids}
        brand_allocation.append(
            {
                'brand_id': b.id,
                'brand_name': b.name,
                'process_count': len(bp_ids),
                'unique_employee_count': len(unique_emps),
                'is_single_resource': len(unique_emps) == 1,
            }
        )

    # Process-wise unique staffing overview
    process_staffing = []
    for p in active_processes:
        bp_ids = {bp.id for bp in p.brand_processes if bp.status == 'active'}
        unique_emps = {a.employee_id for a in assignments if a.brand_process_id in bp_ids}
        process_staffing.append(
            {
                'process_id': p.id,
                'process_name': p.name,
                'brand_count': len(bp_ids),
                'unique_employee_count': len(unique_emps),
            }
        )

    # Coverage status overview from current roster conflicts vs operating rules
    active_rules = OperatingRule.query.filter_by(status='active').count()
    gapped_bp_ids = set()
    if current_roster:
        for c in RosterConflict.query.filter_by(roster_id=current_roster.id, resolution_status='Open').all():
            if c.brand_process_id and c.conflict_type in ('NO_AVAILABLE_EMPLOYEES', 'INSUFFICIENT_STAFFING'):
                gapped_bp_ids.add(c.brand_process_id)
    total_active_bps = BrandProcess.query.filter_by(status='active').count()

    # Upcoming & recent leaves
    upcoming_leaves = [
        l.to_dict()
        for l in EmployeeLeave.query.filter(EmployeeLeave.end_date >= today)
        .order_by(EmployeeLeave.start_date.asc())
        .limit(10)
        .all()
    ]
    if not upcoming_leaves:
        upcoming_leaves = [
            l.to_dict()
            for l in EmployeeLeave.query.order_by(EmployeeLeave.start_date.desc()).limit(10).all()
        ]

    return jsonify(
        {
            'kpis': {
                'total_employees': len(employees),
                'active_employees': len(active_employees),
                'inactive_employees': len(inactive_employees),
                'total_brands': len(brands),
                'active_brands': len(active_brands),
                'total_processes': len(active_processes),
                'total_pods': len(pods),
                'total_assignments': len(assignments),
                'current_roster_status': current_roster.status if current_roster else 'Not Generated',
                'total_working_assignments': working_assignments_count,
                'total_weekly_offs': weekly_offs_count,
                'total_approved_leaves': (
                    approved_leaves_roster_count if current_roster else total_approved_leaves_records
                ),
                'total_approved_leave_requests': total_approved_leaves_records,
                'total_public_holidays': (
                    public_holidays_roster_count if current_roster else total_public_holidays_records
                ),
                'total_public_holiday_dates': total_public_holidays_records,
                'total_coverage_gaps': coverage_gaps_count,
                'total_scheduling_conflicts': total_conflicts_count,
            },
            'current_roster': current_roster.to_dict(include_summary=True) if current_roster else None,
            'pod_distribution': pod_distribution,
            'brand_allocation': brand_allocation,
            'process_staffing': process_staffing,
            'coverage_status': {
                'total_brand_processes': total_active_bps,
                'active_operating_rules': active_rules,
                'fully_covered_processes': max(0, total_active_bps - len(gapped_bp_ids)),
                'processes_with_gaps': len(gapped_bp_ids),
            },
            'upcoming_leaves': upcoming_leaves,
            'scheduling_alerts': scheduling_alerts,
            'recent_changes': recent_changes,
        }
    ), 200
