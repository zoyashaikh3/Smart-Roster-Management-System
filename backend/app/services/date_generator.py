import calendar
from datetime import date


def get_month_dates(year: int, month: int) -> list[date]:
    """Return all calendar dates in chronological order for the given year and month."""
    if month < 1 or month > 12:
        raise ValueError('Month must be between 1 and 12.')
    _, num_days = calendar.monthrange(year, month)
    return [date(year, month, day) for day in range(1, num_days + 1)]
