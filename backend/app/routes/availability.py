from datetime import date
from flask import Blueprint, jsonify, request
from app.extensions import db
from app.models.availability import (
    EmployeeAvailability,
    EmployeeCompOff,
    EmployeeLeave,
    EmployeeWeeklyOff,
    PublicHoliday,
)
from app.models.employee import Employee
from app.sockets.events import broadcast_event
from app.utils.auth import token_required
from app.utils.validators import parse_date, parse_int

availability_bp = Blueprint('availability', __name__, url_prefix='/api')


# ---------------- WEEKLY OFFS ----------------

@availability_bp.route('/weekly-offs', methods=['GET'])
@token_required
def list_weekly_offs():
    employee_id = request.args.get('employee_id')
    query = EmployeeWeeklyOff.query
    if employee_id:
        query = query.filter_by(employee_id=int(employee_id))
    items = query.order_by(EmployeeWeeklyOff.employee_id.asc(), EmployeeWeeklyOff.day_of_week.asc()).all()
    return jsonify({'weekly_offs': [w.to_dict() for w in items]}), 200


@availability_bp.route('/weekly-offs', methods=['POST'])
@token_required
def create_weekly_off():
    data = request.get_json(silent=True) or {}
    emp_id = data.get('employee_id')
    if not emp_id or not Employee.query.get(int(emp_id)):
        return jsonify({'error': 'Valid employee_id is required.'}), 400
    try:
        dow = parse_int(data.get('day_of_week'), 'day_of_week', min_val=0, max_val=6, required=True)
        start_date = parse_date(
            data.get('effective_start_date') or date.today().isoformat(), 'effective_start_date', required=True
        )
        end_date = parse_date(data.get('effective_end_date'), 'effective_end_date', required=False)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if end_date and end_date < start_date:
        return jsonify({'error': 'Effective end date cannot be earlier than start date.'}), 400

    if data.get('replace_existing', False):
        EmployeeWeeklyOff.query.filter_by(employee_id=int(emp_id), status='active').update({'status': 'inactive'})

    wo = EmployeeWeeklyOff(
        employee_id=int(emp_id),
        day_of_week=dow,
        effective_start_date=start_date,
        effective_end_date=end_date,
        status='active',
    )
    db.session.add(wo)
    db.session.commit()
    payload = {'weekly_off': wo.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 201


@availability_bp.route('/weekly-offs/<int:wo_id>', methods=['PUT'])
@token_required
def update_weekly_off(wo_id):
    wo = EmployeeWeeklyOff.query.get(wo_id)
    if not wo:
        return jsonify({'error': 'Weekly off record not found.'}), 404
    data = request.get_json(silent=True) or {}
    try:
        if 'day_of_week' in data:
            wo.day_of_week = parse_int(data['day_of_week'], 'day_of_week', min_val=0, max_val=6, required=True)
        if 'effective_start_date' in data:
            wo.effective_start_date = parse_date(data['effective_start_date'], 'effective_start_date', required=True)
        if 'effective_end_date' in data:
            wo.effective_end_date = parse_date(data['effective_end_date'], 'effective_end_date', required=False)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400
    if 'status' in data and data['status'] in ('active', 'inactive'):
        wo.status = data['status']
    db.session.commit()
    payload = {'weekly_off': wo.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 200


# ---------------- PLANNED LEAVES ----------------

@availability_bp.route('/leaves', methods=['GET'])
@token_required
def list_leaves():
    employee_id = request.args.get('employee_id')
    status = request.args.get('status')
    query = EmployeeLeave.query
    if employee_id:
        query = query.filter_by(employee_id=int(employee_id))
    if status:
        query = query.filter_by(status=status)
    leaves = query.order_by(EmployeeLeave.start_date.desc()).all()
    return jsonify({'leaves': [l.to_dict() for l in leaves]}), 200


@availability_bp.route('/leaves', methods=['POST'])
@token_required
def create_leave():
    data = request.get_json(silent=True) or {}
    emp_id = data.get('employee_id')
    if not emp_id or not Employee.query.get(int(emp_id)):
        return jsonify({'error': 'Valid employee_id is required.'}), 400

    try:
        start_date = parse_date(data.get('start_date'), 'start_date', required=True)
        end_date = parse_date(data.get('end_date'), 'end_date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if end_date < start_date:
        return jsonify({'error': 'Leave end date cannot be earlier than start date.'}), 400

    status = data.get('status', 'Pending')
    if status not in ('Pending', 'Approved', 'Rejected'):
        return jsonify({'error': 'Leave status must be Pending, Approved, or Rejected.'}), 400

    lv = EmployeeLeave(
        employee_id=int(emp_id),
        leave_type=(data.get('leave_type') or 'Planned Leave').strip(),
        start_date=start_date,
        end_date=end_date,
        reason=(data.get('reason') or '').strip() or None,
        status=status,
    )
    db.session.add(lv)
    db.session.commit()

    payload = {'leave': lv.to_dict()}
    broadcast_event('availability_updated', payload)
    if lv.status == 'Approved':
        broadcast_event('leave_approved', payload)
    return jsonify(payload), 201


@availability_bp.route('/leaves/<int:leave_id>', methods=['PUT'])
@token_required
def update_leave(leave_id):
    lv = EmployeeLeave.query.get(leave_id)
    if not lv:
        return jsonify({'error': 'Leave record not found.'}), 404

    data = request.get_json(silent=True) or {}
    prev_status = lv.status
    try:
        if 'start_date' in data:
            lv.start_date = parse_date(data['start_date'], 'start_date', required=True)
        if 'end_date' in data:
            lv.end_date = parse_date(data['end_date'], 'end_date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if lv.end_date < lv.start_date:
        return jsonify({'error': 'Leave end date cannot be earlier than start date.'}), 400

    if 'leave_type' in data and data['leave_type']:
        lv.leave_type = data['leave_type'].strip()
    if 'reason' in data:
        lv.reason = (data['reason'] or '').strip() or None
    if 'status' in data:
        if data['status'] not in ('Pending', 'Approved', 'Rejected'):
            return jsonify({'error': 'Status must be Pending, Approved, or Rejected.'}), 400
        lv.status = data['status']

    db.session.commit()
    payload = {'leave': lv.to_dict()}
    broadcast_event('availability_updated', payload)
    if lv.status == 'Approved' and prev_status != 'Approved':
        broadcast_event('leave_approved', payload)
    return jsonify(payload), 200


# ---------------- COMP-OFFS ----------------

@availability_bp.route('/comp-offs', methods=['GET'])
@token_required
def list_comp_offs():
    employee_id = request.args.get('employee_id')
    status = request.args.get('status')
    query = EmployeeCompOff.query
    if employee_id:
        query = query.filter_by(employee_id=int(employee_id))
    if status:
        query = query.filter_by(status=status)
    items = query.order_by(EmployeeCompOff.comp_off_date.desc()).all()
    return jsonify({'comp_offs': [c.to_dict() for c in items]}), 200


@availability_bp.route('/comp-offs', methods=['POST'])
@token_required
def create_comp_off():
    data = request.get_json(silent=True) or {}
    emp_id = data.get('employee_id')
    if not emp_id or not Employee.query.get(int(emp_id)):
        return jsonify({'error': 'Valid employee_id is required.'}), 400
    try:
        co_date = parse_date(data.get('comp_off_date'), 'comp_off_date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    status = data.get('status', 'Pending')
    if status not in ('Pending', 'Approved', 'Rejected'):
        return jsonify({'error': 'Status must be Pending, Approved, or Rejected.'}), 400

    co = EmployeeCompOff(
        employee_id=int(emp_id),
        comp_off_date=co_date,
        reason=(data.get('reason') or '').strip() or None,
        status=status,
    )
    db.session.add(co)
    db.session.commit()
    payload = {'comp_off': co.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 201


@availability_bp.route('/comp-offs/<int:comp_off_id>', methods=['PUT'])
@token_required
def update_comp_off(comp_off_id):
    co = EmployeeCompOff.query.get(comp_off_id)
    if not co:
        return jsonify({'error': 'Comp-off record not found.'}), 404
    data = request.get_json(silent=True) or {}
    if 'status' in data:
        if data['status'] not in ('Pending', 'Approved', 'Rejected'):
            return jsonify({'error': 'Status must be Pending, Approved, or Rejected.'}), 400
        co.status = data['status']
    if 'reason' in data:
        co.reason = (data['reason'] or '').strip() or None
    db.session.commit()
    payload = {'comp_off': co.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 200


# ---------------- PUBLIC HOLIDAYS ----------------

@availability_bp.route('/public-holidays', methods=['GET'])
@token_required
def list_public_holidays():
    holidays = PublicHoliday.query.order_by(PublicHoliday.holiday_date.asc()).all()
    return jsonify({'public_holidays': [h.to_dict() for h in holidays]}), 200


@availability_bp.route('/public-holidays', methods=['POST'])
@token_required
def create_public_holiday():
    data = request.get_json(silent=True) or {}
    name = (data.get('name') or '').strip()
    if not name:
        return jsonify({'error': 'Holiday name is required.'}), 400
    try:
        h_date = parse_date(data.get('holiday_date'), 'holiday_date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if PublicHoliday.query.filter_by(holiday_date=h_date, name=name).first():
        return jsonify({'error': 'This public holiday already exists for that date.'}), 409

    holiday = PublicHoliday(
        name=name,
        holiday_date=h_date,
        description=(data.get('description') or '').strip() or None,
        applicable_calendar=(data.get('applicable_calendar') or 'All').strip(),
        status='active',
    )
    db.session.add(holiday)
    db.session.commit()
    payload = {'public_holiday': holiday.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 201


@availability_bp.route('/public-holidays/<int:holiday_id>', methods=['PUT'])
@token_required
def update_public_holiday(holiday_id):
    holiday = PublicHoliday.query.get(holiday_id)
    if not holiday:
        return jsonify({'error': 'Public holiday not found.'}), 404
    data = request.get_json(silent=True) or {}
    if 'name' in data and data['name']:
        holiday.name = data['name'].strip()
    if 'holiday_date' in data:
        try:
            holiday.holiday_date = parse_date(data['holiday_date'], 'holiday_date', required=True)
        except ValueError as exc:
            return jsonify({'error': str(exc)}), 400
    if 'description' in data:
        holiday.description = (data['description'] or '').strip() or None
    if 'applicable_calendar' in data and data['applicable_calendar']:
        holiday.applicable_calendar = data['applicable_calendar'].strip()
    if 'status' in data and data['status'] in ('active', 'inactive'):
        holiday.status = data['status']
    db.session.commit()
    payload = {'public_holiday': holiday.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 200


@availability_bp.route('/public-holidays/<int:holiday_id>', methods=['DELETE'])
@token_required
def delete_public_holiday(holiday_id):
    holiday = PublicHoliday.query.get(holiday_id)
    if not holiday:
        return jsonify({'error': 'Public holiday not found.'}), 404
    db.session.delete(holiday)
    db.session.commit()
    broadcast_event('availability_updated', {'deleted_holiday_id': holiday_id})
    return jsonify({'message': 'Public holiday deleted.'}), 200


# ---------------- DATE-SPECIFIC AVAILABILITY OVERRIDES ----------------

@availability_bp.route('/availability', methods=['GET'])
@token_required
def list_availability():
    employee_id = request.args.get('employee_id')
    query = EmployeeAvailability.query
    if employee_id:
        query = query.filter_by(employee_id=int(employee_id))
    overrides = query.order_by(EmployeeAvailability.date.desc()).all()
    return jsonify(
        {
            'availability_overrides': [o.to_dict() for o in overrides],
            'weekly_offs': [w.to_dict() for w in EmployeeWeeklyOff.query.filter_by(status='active').all()],
            'leaves': [l.to_dict() for l in EmployeeLeave.query.order_by(EmployeeLeave.start_date.desc()).all()],
            'comp_offs': [c.to_dict() for c in EmployeeCompOff.query.order_by(EmployeeCompOff.comp_off_date.desc()).all()],
            'public_holidays': [h.to_dict() for h in PublicHoliday.query.filter_by(status='active').all()],
        }
    ), 200


@availability_bp.route('/availability', methods=['POST'])
@token_required
def upsert_availability():
    data = request.get_json(silent=True) or {}
    emp_id = data.get('employee_id')
    if not emp_id or not Employee.query.get(int(emp_id)):
        return jsonify({'error': 'Valid employee_id is required.'}), 400
    try:
        target_date = parse_date(data.get('date'), 'date', required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    is_available = bool(data.get('is_available', False))
    availability_type = data.get('availability_type') or ('available_override' if is_available else 'unavailable')
    reason = (data.get('reason') or '').strip() or None

    existing = EmployeeAvailability.query.filter_by(employee_id=int(emp_id), date=target_date).first()
    if existing:
        existing.is_available = is_available
        existing.availability_type = availability_type
        existing.reason = reason
        record = existing
    else:
        record = EmployeeAvailability(
            employee_id=int(emp_id),
            date=target_date,
            is_available=is_available,
            availability_type=availability_type,
            reason=reason,
        )
        db.session.add(record)

    db.session.commit()
    payload = {'availability': record.to_dict()}
    broadcast_event('availability_updated', payload)
    return jsonify(payload), 201


@availability_bp.route('/availability/<int:override_id>', methods=['DELETE'])
@token_required
def delete_availability(override_id):
    record = EmployeeAvailability.query.get(override_id)
    if not record:
        return jsonify({'error': 'Availability override not found.'}), 404
    db.session.delete(record)
    db.session.commit()
    broadcast_event('availability_updated', {'deleted_override_id': override_id})
    return jsonify({'message': 'Availability override removed.'}), 200
