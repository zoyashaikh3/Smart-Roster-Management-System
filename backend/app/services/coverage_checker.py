from datetime import date
from app.models.roster import RosterEntry
from app.models.assignment import OperatingRule
from app.models.availability import PublicHoliday
from app.models.process import BrandProcess
from app.services.operating_calendar import (
    get_active_operating_rule,
    get_public_holiday,
    is_process_operating_on_date,
)


def calculate_daily_coverage(
    entries: list[RosterEntry],
    brand_processes: list[BrandProcess],
    operating_rules: list[OperatingRule],
    public_holidays: list[PublicHoliday],
    dates: list[date],
) -> list[dict]:
    """
    Compute required vs actual coverage per brand_process per date.
    Counts unique employees assigned to each brand_process on each date.
    """
    # Map (date, bp_id) -> set of employee_ids working that bp
    actual_map: dict[tuple[date, int], set[int]] = {}
    for entry in entries:
        if entry.status != 'Working':
            continue
        for pa in entry.process_assignments:
            key = (entry.roster_date, pa.brand_process_id)
            actual_map.setdefault(key, set()).add(entry.employee_id)

    coverage_rows = []
    for target_date in dates:
        holiday = get_public_holiday(public_holidays, target_date)
        for bp in brand_processes:
            rule = get_active_operating_rule(operating_rules, bp.id, target_date)
            is_op, required, reason = is_process_operating_on_date(rule, target_date, holiday)
            assigned_emps = actual_map.get((target_date, bp.id), set())
            actual = len(assigned_emps)
            missing = max(0, required - actual) if is_op else 0
            coverage_rows.append(
                {
                    'date': target_date.isoformat(),
                    'brand_process_id': bp.id,
                    'brand_id': bp.brand_id,
                    'brand_name': bp.brand.name if bp.brand else None,
                    'process_id': bp.process_id,
                    'process_name': bp.process.name if bp.process else None,
                    'is_operating': is_op,
                    'operating_reason': reason,
                    'required_coverage': required,
                    'actual_coverage': actual,
                    'missing_coverage': missing,
                    'assigned_employee_ids': sorted(assigned_emps),
                }
            )
    return coverage_rows
