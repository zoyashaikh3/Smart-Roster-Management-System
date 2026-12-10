import calendar
from collections import defaultdict
from datetime import date
from app.extensions import db
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.availability import (
    EmployeeAvailability,
    EmployeeCompOff,
    EmployeeLeave,
    EmployeeWeeklyOff,
    PublicHoliday,
)
from app.models.conflict import RosterChangeHistory
from app.models.employee import Employee
from app.models.process import BrandProcess
from app.models.roster import Roster, RosterEntry, RosterEntryAssignment
from app.services.availability_checker import check_employee_availability
from app.services.date_generator import get_month_dates
from app.services.eligibility_checker import (
    get_effective_assignments_for_employee,
    has_incompatible_process_conflict,
)
from app.services.operating_calendar import (
    get_active_operating_rule,
    get_public_holiday,
    is_process_operating_on_date,
)
from app.services.roster_validator import validate_roster
from app.services.workload_checker import can_accept_workload, get_employee_max_workload


def generate_monthly_roster(
    year: int,
    month: int,
    scope: str = 'company',
    scope_id: int | None = None,
    generated_by: str = 'Operations Manager',
    notes: str | None = None,
    name: str | None = None,
) -> tuple[Roster, dict]:
    """
    Deterministic constraint-aware greedy monthly roster generator.
    Prioritizes most constrained brand-process-date requirements first, respects
    availability, weekly offs, public holidays, approved leaves/comp-offs,
    workload limits, and incompatible process rules, and guarantees at most one
    employee-day record per employee per date.
    """
    dates = get_month_dates(year, month)
    month_start, month_end = dates[0], dates[-1]
    month_label = f'{calendar.month_name[month]} {year}'

    # Load active organization & scheduling inputs
    all_employees = Employee.query.order_by(Employee.id.asc()).all()
    if scope == 'pod' and scope_id:
        employees = [e for e in all_employees if e.pod_id == scope_id]
    elif scope == 'brand' and scope_id:
        brand_bp_ids = {bp.id for bp in BrandProcess.query.filter_by(brand_id=scope_id, status='active').all()}
        emp_ids = {
            a.employee_id
            for a in EmployeeAssignment.query.filter_by(status='active').all()
            if a.brand_process_id in brand_bp_ids
        }
        employees = [e for e in all_employees if e.id in emp_ids]
    else:
        employees = all_employees

    # Include employees who are active at any time during the target month
    relevant_employees = [
        e
        for e in employees
        if e.employment_status == 'active'
        and e.joining_date <= month_end
        and (e.last_working_date is None or e.last_working_date >= month_start)
    ]

    all_bps = BrandProcess.query.filter_by(status='active').all()
    active_bps = [
        bp
        for bp in all_bps
        if bp.brand and bp.brand.status == 'active' and bp.process and bp.process.status == 'active'
    ]
    if scope == 'brand' and scope_id:
        active_bps = [bp for bp in active_bps if bp.brand_id == scope_id]
    elif scope == 'pod' and scope_id:
        pod_emp_ids = {e.id for e in relevant_employees}
        pod_bp_ids = {
            a.brand_process_id
            for a in EmployeeAssignment.query.filter_by(status='active').all()
            if a.employee_id in pod_emp_ids
        }
        active_bps = [bp for bp in active_bps if bp.id in pod_bp_ids]

    allowed_bp_ids = {bp.id for bp in active_bps}
    assignments = EmployeeAssignment.query.filter_by(status='active').order_by(EmployeeAssignment.id.asc()).all()
    operating_rules = OperatingRule.query.filter_by(status='active').all()
    weekly_offs = EmployeeWeeklyOff.query.filter_by(status='active').all()
    public_holidays = PublicHoliday.query.filter_by(status='active').all()
    leaves = EmployeeLeave.query.filter_by(status='Approved').all()
    comp_offs = EmployeeCompOff.query.filter_by(status='Approved').all()
    availability_overrides = EmployeeAvailability.query.all()

    # Determine version number for same (year, month, scope, scope_id)
    existing_count = Roster.query.filter_by(year=year, month=month, scope=scope, scope_id=scope_id).count()
    version = existing_count + 1
    roster_name = name or f'{month_label} Roster ({scope.capitalize()} v{version})'

    roster = Roster(
        name=roster_name,
        month=month,
        year=year,
        scope=scope,
        scope_id=scope_id,
        version=version,
        status='Draft',
        generated_by=generated_by,
        notes=notes,
    )
    db.session.add(roster)
    db.session.flush()

    # Precompute whether each employee has any assignment operating on public holidays
    emp_holiday_capable: dict[int, bool] = {}
    for emp in relevant_employees:
        emp_bps = {a.brand_process_id for a in assignments if a.employee_id == emp.id}
        emp_holiday_capable[emp.id] = any(
            r.works_on_public_holidays for r in operating_rules if r.brand_process_id in emp_bps
        )

    # Fairness counters across the month
    working_days_count: dict[int, int] = defaultdict(int)
    weekend_holiday_count: dict[int, int] = defaultdict(int)
    emp_map = {e.id: e for e in relevant_employees}

    # Build day-by-day allocations
    for target_date in dates:
        holiday = get_public_holiday(public_holidays, target_date)

        # Evaluate availability & eligible assignments per employee on target_date
        emp_avail: dict[int, dict] = {}
        emp_effective_assigns: dict[int, list[EmployeeAssignment]] = {}
        day_assigned_bps: dict[int, list[BrandProcess]] = defaultdict(list)
        day_assign_objects: dict[int, list[tuple[EmployeeAssignment, bool]]] = defaultdict(list)
        day_workload: dict[int, int] = defaultdict(int)

        for emp in relevant_employees:
            avail = check_employee_availability(
                employee=emp,
                target_date=target_date,
                weekly_offs=weekly_offs,
                approved_leaves=leaves,
                approved_comp_offs=comp_offs,
                availability_overrides=availability_overrides,
                holiday=holiday,
                has_operating_holiday_work=emp_holiday_capable.get(emp.id, False),
            )
            emp_avail[emp.id] = avail
            if avail['available']:
                emp_effective_assigns[emp.id] = get_effective_assignments_for_employee(
                    emp.id, target_date, assignments, allowed_bp_ids=allowed_bp_ids
                )
            else:
                emp_effective_assigns[emp.id] = []

        # Determine operating requirements for target_date
        operating_requirements = []
        for bp in active_bps:
            rule = get_active_operating_rule(operating_rules, bp.id, target_date)
            is_op, min_cov, _ = is_process_operating_on_date(rule, target_date, holiday)
            if not is_op or min_cov <= 0:
                continue

            # Find all available eligible employees for this brand_process on target_date
            candidates: list[tuple[Employee, EmployeeAssignment]] = []
            for emp in relevant_employees:
                if not emp_avail[emp.id]['available']:
                    continue
                for assign in emp_effective_assigns[emp.id]:
                    if assign.brand_process_id == bp.id:
                        candidates.append((emp, assign))
                        break

            operating_requirements.append(
                {
                    'bp': bp,
                    'required': min_cov,
                    'candidates': candidates,
                }
            )

        # Most Constrained First: fewest candidates -> higher required coverage -> deterministic bp.id
        operating_requirements.sort(
            key=lambda req: (len(req['candidates']), -req['required'], req['bp'].id)
        )

        is_weekend_or_holiday = target_date.weekday() == 6 or holiday is not None

        # Pass 1: Satisfy minimum coverage for each operating brand-process (most constrained first)
        for req in operating_requirements:
            bp = req['bp']
            required = req['required']
            assigned_emp_ids = set()

            # Rank candidates fairly & deterministically
            def candidate_sort_key(pair: tuple[Employee, EmployeeAssignment]):
                emp, assign = pair
                # Prefer primary assignment, fewer weekend/holiday shifts if applicable, fewer working days, lower daily load
                wh_penalty = weekend_holiday_count[emp.id] if is_weekend_or_holiday else 0
                return (
                    0 if assign.is_primary else 1,
                    wh_penalty,
                    working_days_count[emp.id],
                    day_workload[emp.id],
                    emp.id,
                )

            ranked_candidates = sorted(req['candidates'], key=candidate_sort_key)

            for emp, assign in ranked_candidates:
                if len(assigned_emp_ids) >= required:
                    break
                max_wl = get_employee_max_workload(emp)
                if not can_accept_workload(day_workload[emp.id], assign.allocated_workload, max_wl):
                    continue
                has_incomp, _ = has_incompatible_process_conflict(day_assigned_bps[emp.id], bp)
                if has_incomp:
                    continue

                day_assigned_bps[emp.id].append(bp)
                day_assign_objects[emp.id].append((assign, False))
                day_workload[emp.id] += assign.allocated_workload
                assigned_emp_ids.add(emp.id)

        # Pass 2: Assign remaining primary operating brand-processes for available employees
        # so multi-process or shared-process staff who are scheduled to work cover their active assignments
        operating_bp_ids = {req['bp'].id for req in operating_requirements}
        bp_lookup = {req['bp'].id: req['bp'] for req in operating_requirements}

        for emp in relevant_employees:
            if not emp_avail[emp.id]['available']:
                continue
            max_wl = get_employee_max_workload(emp)
            for assign in emp_effective_assigns[emp.id]:
                if not assign.is_primary:
                    continue
                if assign.brand_process_id not in operating_bp_ids:
                    continue
                bp = bp_lookup[assign.brand_process_id]
                if any(existing_bp.id == bp.id for existing_bp in day_assigned_bps[emp.id]):
                    continue
                if not can_accept_workload(day_workload[emp.id], assign.allocated_workload, max_wl):
                    continue
                has_incomp, _ = has_incompatible_process_conflict(day_assigned_bps[emp.id], bp)
                if has_incomp:
                    continue
                day_assigned_bps[emp.id].append(bp)
                day_assign_objects[emp.id].append((assign, False))
                day_workload[emp.id] += assign.allocated_workload

        # Persist strictly ONE RosterEntry per (roster_id, employee_id, roster_date)
        for emp in relevant_employees:
            avail = emp_avail[emp.id]
            assigned_list = day_assign_objects[emp.id]

            if not avail['available']:
                entry_status = avail['status']
                entry_notes = avail['reason']
                total_wl = 0
            elif len(assigned_list) > 0:
                entry_status = 'Working'
                entry_notes = None
                total_wl = day_workload[emp.id]
                working_days_count[emp.id] += 1
                if is_weekend_or_holiday:
                    weekend_holiday_count[emp.id] += 1
            else:
                # Employee was available, check if any of their assigned brands even operated today
                has_operating_bp = any(
                    a.brand_process_id in operating_bp_ids for a in emp_effective_assigns[emp.id]
                )
                if holiday is not None and not has_operating_bp:
                    entry_status = 'Public Holiday'
                    entry_notes = f'Public Holiday: {holiday.name}'
                elif not has_operating_bp and len(emp_effective_assigns[emp.id]) > 0:
                    entry_status = 'Public Holiday' if holiday is not None else 'Weekly Off'
                    entry_notes = 'Assigned brand-processes do not operate on this date.'
                else:
                    entry_status = 'Unassigned'
                    entry_notes = 'Available but not assigned to an operating process requirement.'
                total_wl = 0

            entry = RosterEntry(
                roster_id=roster.id,
                employee_id=emp.id,
                roster_date=target_date,
                status=entry_status,
                shift_name='Standard Shift',
                total_workload=total_wl,
                notes=entry_notes,
                is_manually_edited=False,
            )
            db.session.add(entry)
            db.session.flush()

            for assign_obj, is_backup in assigned_list:
                db.session.add(
                    RosterEntryAssignment(
                        roster_entry_id=entry.id,
                        brand_process_id=assign_obj.brand_process_id,
                        employee_assignment_id=assign_obj.id,
                        allocated_workload=assign_obj.allocated_workload,
                        is_backup=is_backup,
                    )
                )

    db.session.add(
        RosterChangeHistory(
            roster_id=roster.id,
            change_type='generated',
            changed_field='status',
            previous_value=None,
            new_value='Draft',
            reason=f'Generated {month_label} roster ({scope} scope) for {len(relevant_employees)} employees.',
            changed_by=generated_by,
        )
    )
    db.session.flush()

    validation_summary = validate_roster(roster, changed_by=generated_by, record_history=True)
    return roster, validation_summary
