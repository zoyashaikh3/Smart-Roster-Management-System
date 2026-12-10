from datetime import date
from app.models.assignment import OperatingRule
from app.models.availability import PublicHoliday


def get_active_operating_rule(
    rules: list[OperatingRule], brand_process_id: int, target_date: date
) -> OperatingRule | None:
    """Find the most recent active operating rule effective for brand_process_id on target_date."""
    matching = [
        r
        for r in rules
        if r.brand_process_id == brand_process_id
        and r.status == 'active'
        and r.effective_start_date <= target_date
        and (r.effective_end_date is None or r.effective_end_date >= target_date)
    ]
    if not matching:
        return None
    matching.sort(key=lambda r: (r.effective_start_date, r.id), reverse=True)
    return matching[0]


def get_public_holiday(public_holidays: list[PublicHoliday], target_date: date) -> PublicHoliday | None:
    """Return active PublicHoliday on target_date if any."""
    for h in public_holidays:
        if h.status == 'active' and h.holiday_date == target_date:
            return h
    return None


def is_process_operating_on_date(
    rule: OperatingRule | None, target_date: date, holiday: PublicHoliday | None
) -> tuple[bool, int, str]:
    """
    Determine whether a brand-process operates on target_date and its required minimum coverage.
    Returns (is_operating, required_min_coverage, reason).
    """
    if rule is None:
        return False, 0, 'No active operating rule configured for this date.'

    if holiday is not None and not rule.works_on_public_holidays:
        return False, 0, f'Closed on public holiday ({holiday.name}).'

    weekday = target_date.weekday()
    if not rule.operates_on_weekday(weekday):
        return False, 0, 'Non-operating weekday per brand-process calendar.'

    min_cov = rule.get_min_coverage_for_weekday(weekday)
    if min_cov <= 0:
        return False, 0, 'Minimum coverage configured as 0 for this weekday.'

    return True, min_cov, 'Operating'
