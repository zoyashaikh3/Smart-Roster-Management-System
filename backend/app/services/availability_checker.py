from datetime import date
from app.models.employee import Employee
from app.models.availability import (
    EmployeeWeeklyOff,
    EmployeeLeave,
    EmployeeCompOff,
    EmployeeAvailability,
    PublicHoliday,
)


def check_employee_availability(
    employee: Employee,
    target_date: date,
    weekly_offs: list[EmployeeWeeklyOff],
    approved_leaves: list[EmployeeLeave],
    approved_comp_offs: list[EmployeeCompOff],
    availability_overrides: list[EmployeeAvailability],
    holiday: PublicHoliday | None = None,
    has_operating_holiday_work: bool = False,
) -> dict:
    """
    Evaluate an employee's availability on target_date.
    Returns a dictionary describing availability, resulting status, and reason.
    """
    # 1. Employment status and tenure boundaries
    if employee.employment_status != 'active':
        return {
            'available': False,
            'status': 'Unavailable',
            'reason': 'Employee is inactive.',
            'block_type': 'inactive',
        }
    if employee.joining_date and employee.joining_date > target_date:
        return {
            'available': False,
            'status': 'Unavailable',
            'reason': f'Employee joins on {employee.joining_date.isoformat()}.',
            'block_type': 'not_joined',
        }
    if employee.last_working_date and employee.last_working_date < target_date:
        return {
            'available': False,
            'status': 'Unavailable',
            'reason': f'Employee last working date was {employee.last_working_date.isoformat()}.',
            'block_type': 'departed',
        }

    # 2. Approved leaves (Pending/Rejected never block)
    for lv in approved_leaves:
        if lv.employee_id == employee.id and lv.status == 'Approved':
            if lv.start_date <= target_date <= lv.end_date:
                return {
                    'available': False,
                    'status': 'Leave',
                    'reason': f'Approved {lv.leave_type}: {lv.reason or "Scheduled leave"}',
                    'block_type': 'leave',
                }

    # 3. Approved comp-offs
    for co in approved_comp_offs:
        if co.employee_id == employee.id and co.status == 'Approved' and co.comp_off_date == target_date:
            return {
                'available': False,
                'status': 'Comp-Off',
                'reason': f'Approved Comp-Off: {co.reason or "Compensatory off"}',
                'block_type': 'comp_off',
            }

    # 4. Date-specific explicit availability overrides
    override = next(
        (ov for ov in availability_overrides if ov.employee_id == employee.id and ov.date == target_date),
        None,
    )
    if override is not None:
        if not override.is_available:
            return {
                'available': False,
                'status': 'Unavailable',
                'reason': override.reason or 'Marked unavailable for this date.',
                'block_type': 'override_unavailable',
            }
        # Explicit available override can allow working even on a weekly off
        return {
            'available': True,
            'status': 'Working',
            'reason': override.reason or 'Explicitly marked available.',
            'block_type': None,
            'override_available': True,
        }

    # 5. Weekly offs
    weekday = target_date.weekday()
    matching_wo = [
        wo
        for wo in weekly_offs
        if wo.employee_id == employee.id
        and wo.status == 'active'
        and wo.day_of_week == weekday
        and wo.effective_start_date <= target_date
        and (wo.effective_end_date is None or wo.effective_end_date >= target_date)
    ]
    if matching_wo:
        return {
            'available': False,
            'status': 'Weekly Off',
            'reason': 'Scheduled weekly off.',
            'block_type': 'weekly_off',
        }

    # 6. Public holiday when none of employee's assigned processes operate on holidays
    if holiday is not None and not has_operating_holiday_work:
        return {
            'available': False,
            'status': 'Public Holiday',
            'reason': f'Public Holiday: {holiday.name}',
            'block_type': 'public_holiday',
        }

    return {
        'available': True,
        'status': 'Working',
        'reason': 'Available',
        'block_type': None,
    }
