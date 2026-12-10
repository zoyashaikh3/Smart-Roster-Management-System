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
from app.services.eligibility_checker import has_incompatible_process_conflict
from app.services.operating_calendar import get_public_holiday
from app.services.workload_checker import can_accept_workload, get_employee_max_workload


def recommend_backups(
    roster: Roster,
    target_date: date,
    brand_process_id: int,
    exclude_employee_ids: set[int] | None = None,
) -> dict:
    """
    Deterministic backup recommender for a (roster, target_date, brand_process_id).
    Only recommends employees qualified for the required process (either direct
    brand_process assignment or active same-process assignment on another brand).
    Explains clearly why each candidate is eligible or ineligible.
    """
    exclude_ids = exclude_employee_ids or set()
    target_bp = BrandProcess.query.get(brand_process_id)
    if not target_bp:
        raise ValueError('Target brand-process not found.')

    all_employees = Employee.query.order_by(Employee.name.asc()).all()
    assignments = EmployeeAssignment.query.filter_by(status='active').all()
    operating_rules = OperatingRule.query.filter_by(status='active').all()
    weekly_offs = EmployeeWeeklyOff.query.filter_by(status='active').all()
    public_holidays = PublicHoliday.query.filter_by(status='active').all()
    leaves = EmployeeLeave.query.filter_by(status='Approved').all()
    comp_offs = EmployeeCompOff.query.filter_by(status='Approved').all()
    availability_overrides = EmployeeAvailability.query.all()
    day_entries = {
        e.employee_id: e
        for e in RosterEntry.query.filter_by(roster_id=roster.id, roster_date=target_date).all()
    }
    holiday = get_public_holiday(public_holidays, target_date)

    eligible_backups = []
    ineligible_candidates = []

    for emp in all_employees:
        if emp.id in exclude_ids:
            continue

        # Check qualification for target process on target_date
        emp_active_assigns = [
            a
            for a in assignments
            if a.employee_id == emp.id
            and a.effective_start_date <= target_date
            and (a.effective_end_date is None or a.effective_end_date >= target_date)
        ]
        direct_assign = next((a for a in emp_active_assigns if a.brand_process_id == brand_process_id), None)
        same_process_assign = next(
            (
                a
                for a in emp_active_assigns
                if a.brand_process and a.brand_process.process_id == target_bp.process_id
            ),
            None,
        )

        # Do NOT recommend employees who are not qualified for the required process
        if direct_assign is None and same_process_assign is None:
            continue

        qualification_tier = (
            'Direct Brand-Process Assignment' if direct_assign is not None else 'Cross-Brand Same-Process Qualified'
        )
        needed_workload = direct_assign.allocated_workload if direct_assign else same_process_assign.allocated_workload
        # Keep backup workload reasonable if cross-brand
        if direct_assign is None:
            needed_workload = min(needed_workload, 35)

        reasons = []
        eligible = True

        # Active & availability check
        emp_holiday_capable = any(
            r.works_on_public_holidays
            for r in operating_rules
            if r.brand_process_id in {a.brand_process_id for a in emp_active_assigns}
        )
        avail = check_employee_availability(
            employee=emp,
            target_date=target_date,
            weekly_offs=weekly_offs,
            approved_leaves=leaves,
            approved_comp_offs=comp_offs,
            availability_overrides=availability_overrides,
            holiday=holiday,
            has_operating_holiday_work=emp_holiday_capable,
        )
        if not avail['available']:
            eligible = False
            reasons.append(f'Unavailable on {target_date}: {avail["reason"]}')

        entry = day_entries.get(emp.id)
        current_workload = 0
        current_status = avail['status']
        already_assigned_bps = []

        if entry is not None:
            current_status = entry.status
            if entry.status in ('Leave', 'Comp-Off', 'Weekly Off', 'Unavailable') and not avail.get(
                'override_available'
            ):
                if avail['available']:
                    eligible = False
                    reasons.append(f'Roster entry status is {entry.status}.')
            elif entry.status == 'Working':
                current_workload = entry.total_workload or 0
                already_assigned_bps = [pa.brand_process for pa in entry.process_assignments if pa.brand_process]
                if any(pa.brand_process_id == brand_process_id for pa in entry.process_assignments):
                    eligible = False
                    reasons.append('Already assigned to this brand-process on this date.')

        # Compatibility check
        has_incomp, incomp_reason = has_incompatible_process_conflict(already_assigned_bps, target_bp)
        if has_incomp:
            eligible = False
            reasons.append(incomp_reason)

        # Workload capacity check
        max_wl = get_employee_max_workload(emp)
        remaining_capacity = max(0, max_wl - current_workload)
        if not can_accept_workload(current_workload, needed_workload, max_wl):
            eligible = False
            reasons.append(
                f'Insufficient workload capacity: current {current_workload}% + {needed_workload}% > max {max_wl}%.'
            )

        if eligible:
            reasons.append(
                f'{qualification_tier}; available with {remaining_capacity}% remaining capacity '
                f'(required {needed_workload}%).'
            )

        item = {
            'employee_id': emp.id,
            'employee_code': emp.employee_code,
            'employee_name': emp.name,
            'pod_name': emp.pod.name if emp.pod else None,
            'qualification_tier': qualification_tier,
            'is_direct_assignment': direct_assign is not None,
            'eligible': eligible,
            'current_status': current_status,
            'current_workload': current_workload,
            'needed_workload': needed_workload,
            'max_workload': max_wl,
            'remaining_capacity': remaining_capacity,
            'reasons': reasons,
        }
        if eligible:
            eligible_backups.append(item)
        else:
            ineligible_candidates.append(item)

    # Sort direct assignments first, then highest remaining capacity
    eligible_backups.sort(
        key=lambda x: (0 if x['is_direct_assignment'] else 1, -x['remaining_capacity'], x['employee_id'])
    )

    return {
        'roster_id': roster.id,
        'date': target_date.isoformat(),
        'brand_process_id': brand_process_id,
        'brand_name': target_bp.brand.name if target_bp.brand else None,
        'process_name': target_bp.process.name if target_bp.process else None,
        'eligible_backups': eligible_backups,
        'ineligible_candidates': ineligible_candidates,
    }
