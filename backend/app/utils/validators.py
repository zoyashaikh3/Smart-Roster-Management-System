import re
from datetime import date, datetime

EMAIL_REGEX = re.compile(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')


def is_valid_email(email: str) -> bool:
    if not email or not isinstance(email, str):
        return False
    return bool(EMAIL_REGEX.match(email.strip()))


def parse_date(value, field_name='date', required=False) -> date | None:
    if value is None or value == '':
        if required:
            raise ValueError(f'{field_name} is required.')
        return None
    if isinstance(value, date) and not isinstance(value, datetime):
        return value
    if isinstance(value, str):
        try:
            return datetime.strptime(value.strip()[:10], '%Y-%m-%d').date()
        except ValueError as exc:
            raise ValueError(f'Invalid {field_name} format. Expected YYYY-MM-DD.') from exc
    raise ValueError(f'Invalid {field_name} value.')


def parse_int(value, field_name='value', min_val=None, max_val=None, required=False) -> int | None:
    if value is None or value == '':
        if required:
            raise ValueError(f'{field_name} is required.')
        return None
    try:
        parsed = int(value)
    except (TypeError, ValueError) as exc:
        raise ValueError(f'{field_name} must be an integer.') from exc
    if min_val is not None and parsed < min_val:
        raise ValueError(f'{field_name} must be at least {min_val}.')
    if max_val is not None and parsed > max_val:
        raise ValueError(f'{field_name} must be at most {max_val}.')
    return parsed
