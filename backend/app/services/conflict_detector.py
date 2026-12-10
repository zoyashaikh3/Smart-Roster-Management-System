from collections import defaultdict
from datetime import date
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.availability import (
    EmployeeAvailability,
    EmployeeCompOff,
    EmployeeLeave,
    EmployeeWeeklyOff,
    PublicHoliday,
)
from app.models.employee import Employee
from app.models.process import BrandProcess
from app.models.roster import Roster, RosterEntry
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
from app.services.workload_checker import get_employee_max_workload


def get_scoped_brand_processes(
    roster: Roster,
    all_brand_processes: list[BrandProcess],
    all_assignments: list[EmployeeAssignment],
    scoped_employees: list[Employee],
) -> list[BrandProcess]:
    active_bps = [
        bp
        for bp in all_brand_processes
        if bp.status == 'active'
        and bp.brand
        and bp.brand.status == 'active'
        and bp.process
        and bp.process.status == 'active'
    ]
    if roster.scope == 'brand' and roster.scope_id:
        return [bp for bp in active_bps if bp.brand_id == roster.scope_id]
    if roster.scope == 'pod' and roster.scope_id:
        emp_ids = {e.id for e in scoped_employees}
        bp_ids = {a.brand_process_id for a in all_assignments if a.status == 'active' and a.employee_id in emp_ids}
        return [bp for bp in active_bps if bp.id in bp_ids]
    return active_bps


def detect_roster_conflicts(
    roster: Roster,
    entries: list[RosterEntry],
    employees: list[Employee],
    brand_processes: list[BrandProcess],
    assignments: list[EmployeeAssignment],
    operating_rules: list[OperatingRule],
    weekly_offs: list[EmployeeWeeklyOff],
    public_holidays: list[PublicHoliday],
    leaves: list[EmployeeLeave],
    comp_offs: list[EmployeeCompOff],
    availability_overrides: list[EmployeeAvailability],
) -> list[dict]:
    """
    Perform comprehensive hard and soft constraint validation on a roster.
    Does not silently mutate or fix roster entries.
    """
    conflicts: list[dict] = []
    dates = get_month_dates(roster.year, roster.month)
    emp_map = {e.id: e for e in employees}
    bp_map = {bp.id: bp for bp in brand_processes}

    scoped_employees = employees
    if roster.scope == 'pod' and roster.scope_id:
        scoped_employees = [e for e in employees if e.pod_id == roster.scope_id]
    elif roster.scope == 'brand' and roster.scope_id:
        brand_bp_ids = {bp.id for bp in brand_processes if bp.brand_id == roster.scope_id}
        assigned_emp_ids = {
            a.employee_id for a in assignments if a.status == 'active' and a.brand_process_id in brand_bp_ids
        }
        scoped_employees = [e for e in employees if e.id in assigned_emp_ids]

    scoped_bps = get_scoped_brand_processes(roster, brand_processes, assignments, scoped_employees)
    scoped_bp_ids = {bp.id for bp in scoped_bps}

    # Build lookup structures
    actual_coverage_map: dict[tuple[date, int], set[int]] = defaultdict(set)
    weekend_holiday_work_counts: dict[int, int] = defaultdict(int)
    employee_brand_gap_dates: dict[int, set[int]] = defaultdict(set)

    # Track which employees have holiday-operating assignments
    emp_holiday_capable: dict[int, bool] = {}
    for emp in scoped_employees:
        emp_bps = [a.brand_process_id for a in assignments if a.employee_id == emp.id and a.status == 'active']
        emp_holiday_capable[emp.id] = any(
            r.works_on_public_holidays
            for r in operating_rules
            if r.status == 'active' and r.brand_process_id in emp_bps
        )

    # 1. Per-entry employee-level constraint checks
    for entry in entries:
        emp = emp_map.get(entry.employee_id)
        if not emp:
            continue
        target_date = entry.roster_date
        holiday = get_public_holiday(public_holidays, target_date)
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

        if entry.status == 'Working':
            if target_date.weekday() == 6 or holiday is not None:
                weekend_holiday_work_counts[emp.id] += 1

            # Inactive or out-of-tenure employee scheduled
            if avail['block_type'] in ('inactive', 'not_joined', 'departed'):
                conflicts.append(
                    {
                        'conflict_type': 'INACTIVE_EMPLOYEE_SCHEDULED',
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} ({emp.employee_code}) is scheduled as Working on {target_date} but {avail["reason"]}',
                    }
                )
            elif avail['block_type'] == 'leave':
                conflicts.append(
                    {
                        'conflict_type': 'SCHEDULED_ON_LEAVE',
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} is scheduled as Working on {target_date} during an approved leave ({avail["reason"]}).',
                    }
                )
            elif avail['block_type'] == 'comp_off':
                conflicts.append(
                    {
                        'conflict_type': 'SCHEDULED_ON_COMP_OFF',
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} is scheduled as Working on {target_date} during an approved comp-off.',
                    }
                )
            elif avail['block_type'] == 'weekly_off':
                conflicts.append(
                    {
                        'conflict_type': 'SCHEDULED_ON_WEEKLY_OFF',
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} is scheduled as Working on {target_date}, which is their configured weekly off.',
                    }
                )
            elif avail['block_type'] == 'override_unavailable':
                conflicts.append(
                    {
                        'conflict_type': 'SCHEDULED_WHEN_UNAVAILABLE',
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} is scheduled on {target_date} despite unavailability override: {avail["reason"]}',
                    }
                )

            # Check each process assignment on this Working entry
            effective_assigns = get_effective_assignments_for_employee(emp.id, target_date, assignments)
            effective_bp_ids = {a.brand_process_id for a in effective_assigns}
            # Also allow cross-brand backup if explicitly marked is_backup AND employee has active same-process assignment
            effective_process_ids = {
                a.brand_process.process_id for a in effective_assigns if a.brand_process is not None
            }

            seen_bps: list[BrandProcess] = []
            computed_workload = 0

            for pa in entry.process_assignments:
                bp = bp_map.get(pa.brand_process_id) or pa.brand_process
                if not bp:
                    continue
                actual_coverage_map[(target_date, pa.brand_process_id)].add(emp.id)
                computed_workload += pa.allocated_workload

                # Allocation & effective date check
                if pa.brand_process_id not in effective_bp_ids:
                    is_valid_backup = (
                        pa.is_backup and bp.process_id in effective_process_ids
                    )
                    if not is_valid_backup:
                        # Check if employee has an expired/future assignment for this bp
                        has_any_bp_assign = any(
                            a.employee_id == emp.id and a.brand_process_id == pa.brand_process_id
                            for a in assignments
                        )
                        ctype = 'EXPIRED_ASSIGNMENT' if has_any_bp_assign else 'UNALLOCATED_ASSIGNMENT'
                        conflicts.append(
                            {
                                'conflict_type': ctype,
                                'severity': 'hard',
                                'conflict_date': target_date,
                                'employee_id': emp.id,
                                'brand_id': bp.brand_id,
                                'process_id': bp.process_id,
                                'brand_process_id': bp.id,
                                'required_coverage': 0,
                                'actual_coverage': 0,
                                'missing_coverage': 0,
                                'explanation': (
                                    f'{emp.name} is assigned to {bp.brand.name} - {bp.process.name} on {target_date} '
                                    f'without an active effective resource allocation.'
                                ),
                            }
                        )

                # Operating day check for the scheduled brand-process
                rule = get_active_operating_rule(operating_rules, bp.id, target_date)
                is_op, _, op_reason = is_process_operating_on_date(rule, target_date, holiday)
                if not is_op:
                    conflicts.append(
                        {
                            'conflict_type': 'NON_OPERATING_DAY_SCHEDULED',
                            'severity': 'hard',
                            'conflict_date': target_date,
                            'employee_id': emp.id,
                            'brand_id': bp.brand_id,
                            'process_id': bp.process_id,
                            'brand_process_id': bp.id,
                            'required_coverage': 0,
                            'actual_coverage': 1,
                            'missing_coverage': 0,
                            'explanation': (
                                f'{emp.name} is scheduled for {bp.brand.name} - {bp.process.name} on {target_date}, '
                                f'which is a non-operating day ({op_reason}).'
                            ),
                        }
                    )

                # Incompatible overlapping processes check
                has_incomp, incomp_msg = has_incompatible_process_conflict(seen_bps, bp)
                if has_incomp:
                    conflicts.append(
                        {
                            'conflict_type': 'INCOMPATIBLE_PROCESS_OVERLAP',
                            'severity': 'hard',
                            'conflict_date': target_date,
                            'employee_id': emp.id,
                            'brand_id': bp.brand_id,
                            'process_id': bp.process_id,
                            'brand_process_id': bp.id,
                            'required_coverage': 0,
                            'actual_coverage': 0,
                            'missing_coverage': 0,
                            'explanation': f'{emp.name} on {target_date}: {incomp_msg}',
                        }
                    )
                seen_bps.append(bp)

            max_wl = get_employee_max_workload(emp)
            effective_wl = max(computed_workload, entry.total_workload or 0)
            if effective_wl > max_wl:
                conflicts.append(
                    {
                        'conflict_type': 'WORKLOAD_EXCEEDED',
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': (
                            f'{emp.name} workload on {target_date} is {effective_wl}%, exceeding maximum capacity of {max_wl}%.'
                        ),
                    }
                )

            if len(entry.process_assignments) == 0:
                conflicts.append(
                    {
                        'conflict_type': 'WORKING_WITHOUT_PROCESS',
                        'severity': 'soft',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} is marked Working on {target_date} with no brand-process assignments.',
                    }
                )

        elif entry.status == 'Unassigned' and avail['available']:
            # Only warn if the employee had an active primary assignment operating on target_date
            primary_assigns = [
                a
                for a in get_effective_assignments_for_employee(emp.id, target_date, assignments)
                if a.is_primary and a.brand_process_id in scoped_bp_ids
            ]
            has_operating_primary = any(
                is_process_operating_on_date(
                    get_active_operating_rule(operating_rules, a.brand_process_id, target_date),
                    target_date,
                    holiday,
                )[0]
                for a in primary_assigns
            )
            if has_operating_primary:
                conflicts.append(
                    {
                        'conflict_type': 'UNASSIGNED_AVAILABLE_EMPLOYEE',
                        'severity': 'soft',
                        'conflict_date': target_date,
                        'employee_id': emp.id,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': 0,
                        'actual_coverage': 0,
                        'missing_coverage': 0,
                        'explanation': f'{emp.name} has an operating primary assignment on {target_date} but is Unassigned.',
                    }
                )

    # 2. Coverage requirements per operating brand_process per date
    for target_date in dates:
        holiday = get_public_holiday(public_holidays, target_date)
        for bp in scoped_bps:
            if bp.id not in scoped_bp_ids:
                continue
            rule = get_active_operating_rule(operating_rules, bp.id, target_date)
            is_op, required, _ = is_process_operating_on_date(rule, target_date, holiday)
            if not is_op or required <= 0:
                continue

            actual = len(actual_coverage_map.get((target_date, bp.id), set()))
            if actual < required:
                missing = required - actual
                # Determine if any eligible employee was available at all
                eligible_emps = [
                    a.employee_id
                    for a in assignments
                    if a.status == 'active'
                    and a.brand_process_id == bp.id
                    and a.effective_start_date <= target_date
                    and (a.effective_end_date is None or a.effective_end_date >= target_date)
                ]
                ctype = 'NO_AVAILABLE_EMPLOYEES' if actual == 0 else 'INSUFFICIENT_STAFFING'
                conflicts.append(
                    {
                        'conflict_type': ctype,
                        'severity': 'hard',
                        'conflict_date': target_date,
                        'employee_id': eligible_emps[0] if len(eligible_emps) == 1 else None,
                        'brand_id': bp.brand_id,
                        'process_id': bp.process_id,
                        'brand_process_id': bp.id,
                        'required_coverage': required,
                        'actual_coverage': actual,
                        'missing_coverage': missing,
                        'explanation': (
                            f'{bp.brand.name} - {bp.process.name} on {target_date} requires {required} '
                            f'employee(s), but only {actual} assigned (gap: {missing}).'
                        ),
                    }
                )
                for eid in eligible_emps:
                    employee_brand_gap_dates[eid].add(bp.brand_id)

    # 3. Multi-brand gap detection
    for eid, gapped_brand_ids in employee_brand_gap_dates.items():
        if len(gapped_brand_ids) > 1:
            emp = emp_map.get(eid)
            if emp:
                conflicts.append(
                    {
                        'conflict_type': 'MULTI_BRAND_GAP_IMPACT',
                        'severity': 'soft',
                        'conflict_date': None,
                        'employee_id': eid,
                        'brand_id': None,
                        'process_id': None,
                        'brand_process_id': None,
                        'required_coverage': len(gapped_brand_ids),
                        'actual_coverage': 0,
                        'missing_coverage': len(gapped_brand_ids),
                        'explanation': (
                            f'Unavailability of multi-brand employee {emp.name} impacts coverage across '
                            f'{len(gapped_brand_ids)} brands.'
                        ),
                    }
                )

    # 4. Soft fairness check for Sunday/Holiday working shifts
    if weekend_holiday_work_counts:
        counts = list(weekend_holiday_work_counts.values())
        avg_wh = sum(counts) / len(counts)
        for eid, cnt in weekend_holiday_work_counts.items():
            if cnt >= 4 and cnt - avg_wh >= 2.0:
                emp = emp_map.get(eid)
                if emp:
                    conflicts.append(
                        {
                            'conflict_type': 'UNFAIR_WEEKEND_DISTRIBUTION',
                            'severity': 'soft',
                            'conflict_date': None,
                            'employee_id': eid,
                            'brand_id': None,
                            'process_id': None,
                            'brand_process_id': None,
                            'required_coverage': 0,
                            'actual_coverage': cnt,
                            'missing_coverage': 0,
                            'explanation': (
                                f'{emp.name} is scheduled for {cnt} Sunday/Holiday shifts vs team average {avg_wh:.1f}.'
                            ),
                        }
                    )

    return conflicts
