from datetime import date
from flask import Blueprint, jsonify, request
from app.extensions import db
from app.models.assignment import CoverageRequirement, EmployeeAssignment, OperatingRule
from app.models.employee import Employee
from app.models.process import BrandProcess
from app.sockets.events import broadcast_event
from app.utils.auth import token_required
from app.utils.validators import parse_date, parse_int

assignments_bp = Blueprint('assignments', __name__, url_prefix='/api')


def _dates_overlap(s1: date, e1: date | None, s2: date, e2: date | None) -> bool:
    end1 = e1 or date(9999, 12, 31)
    end2 = e2 or date(9999, 12, 31)
    return s1 <= end2 and s2 <= end1


def _validate_employee_workload(
    employee: Employee,
    new_workload: int,
    start_date: date,
    end_date: date | None,
    exclude_assignment_id: int | None = None,
):
    existing = EmployeeAssignment.query.filter(
        EmployeeAssignment.employee_id == employee.id,
        EmployeeAssignment.status == 'active',
        EmployeeAssignment.id != (exclude_assignment_id or 0),
    ).all()
    overlapping_load = sum(
        a.allocated_workload
        for a in existing
        if _dates_overlap(a.effective_start_date, a.effective_end_date, start_date, end_date)
    )
    max_cap = employee.default_max_workload or 100
    if overlapping_load + new_workload > max_cap:
        raise ValueError(
            f'Workload capacity exceeded for {employee.name}: overlapping active load is '
            f'{overlapping_load}% + {new_workload}% = {overlapping_load + new_workload}% (max {max_cap}%).'
        )


@assignments_bp.route('/assignments', methods=['GET'])
@token_required
def list_assignments():
    employee_id = request.args.get('employee_id')
    brand_id = request.args.get('brand_id')
    process_id = request.args.get('process_id')
    status = request.args.get('status')

    query = EmployeeAssignment.query
    if employee_id:
        query = query.filter(EmployeeAssignment.employee_id == int(employee_id))
    if status:
        query = query.filter(EmployeeAssignment.status == status)

    items = query.order_by(EmployeeAssignment.id.desc()).all()
    if brand_id:
        b_id = int(brand_id)
        items = [a for a in items if a.brand_process and a.brand_process.brand_id == b_id]
    if process_id:
        p_id = int(process_id)
        items = [a for a in items if a.brand_process and a.brand_process.process_id == p_id]

    return jsonify({'assignments': [a.to_dict() for a in items]}), 200


@assignments_bp.route('/assignments', methods=['POST'])
@token_required
def create_assignment():
    data = request.get_json(silent=True) or {}
    employee_id = data.get('employee_id')
    brand_process_id = data.get('brand_process_id')
    brand_id = data.get('brand_id')
    process_id = data.get('process_id')

    if not employee_id:
        return jsonify({'error': 'employee_id is required.'}), 400

    emp = Employee.query.get(int(employee_id))
    if not emp:
        return jsonify({'error': 'Employee not found.'}), 404
    if emp.employment_status != 'active':
        return jsonify({'error': 'Inactive employees cannot receive new assignments.'}), 400

    bp = None
    if brand_process_id:
        bp = BrandProcess.query.get(int(brand_process_id))
    elif brand_id and process_id:
        bp = BrandProcess.query.filter_by(brand_id=int(brand_id), process_id=int(process_id)).first()
        if not bp:
            # Auto-associate brand & process if valid active brand & process exist
            bp = BrandProcess(brand_id=int(brand_id), process_id=int(process_id), status='active')
            db.session.add(bp)
            db.session.flush()
    if not bp or bp.status != 'active':
        return jsonify({'error': 'Selected brand-process combination is invalid or inactive.'}), 400

    try:
        start_date = parse_date(
            data.get('effective_start_date') or date.today().isoformat(), 'effective_start_date', required=True
        )
        end_date = parse_date(data.get('effective_end_date'), 'effective_end_date', required=False)
        allocated_workload = parse_int(
            data.get('allocated_workload', 25), 'allocated_workload', min_val=1, max_val=200, required=True
        )
        max_workload = parse_int(
            data.get('max_workload', emp.default_max_workload or 100),
            'max_workload',
            min_val=10,
            max_val=200,
            required=True,
        )
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if end_date and end_date < start_date:
        return jsonify({'error': 'Effective end date cannot be earlier than effective start date.'}), 400

    dup = EmployeeAssignment.query.filter_by(
        employee_id=emp.id, brand_process_id=bp.id, effective_start_date=start_date
    ).first()
    if dup:
        return jsonify({'error': 'An assignment with this employee, brand-process, and start date already exists.'}), 409

    try:
        _validate_employee_workload(emp, allocated_workload, start_date, end_date)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    assignment = EmployeeAssignment(
        employee_id=emp.id,
        brand_process_id=bp.id,
        effective_start_date=start_date,
        effective_end_date=end_date,
        status='active',
        allocated_workload=allocated_workload,
        max_workload=max_workload,
        is_primary=bool(data.get('is_primary', True)),
        notes=(data.get('notes') or '').strip() or None,
    )
    db.session.add(assignment)
    db.session.commit()

    payload = {'assignment': assignment.to_dict()}
    broadcast_event('assignment_updated', payload)
    return jsonify(payload), 201


@assignments_bp.route('/assignments/<int:assignment_id>', methods=['PUT'])
@token_required
def update_assignment(assignment_id):
    assignment = EmployeeAssignment.query.get(assignment_id)
    if not assignment:
        return jsonify({'error': 'Assignment not found.'}), 404

    data = request.get_json(silent=True) or {}
    emp = assignment.employee

    try:
        start_date = (
            parse_date(data['effective_start_date'], 'effective_start_date', required=True)
            if 'effective_start_date' in data
            else assignment.effective_start_date
        )
        end_date = (
            parse_date(data['effective_end_date'], 'effective_end_date', required=False)
            if 'effective_end_date' in data
            else assignment.effective_end_date
        )
        allocated_workload = (
            parse_int(data['allocated_workload'], 'allocated_workload', min_val=1, max_val=200, required=True)
            if 'allocated_workload' in data
            else assignment.allocated_workload
        )
        max_workload = (
            parse_int(data['max_workload'], 'max_workload', min_val=10, max_val=200, required=True)
            if 'max_workload' in data
            else assignment.max_workload
        )
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if end_date and end_date < start_date:
        return jsonify({'error': 'Effective end date cannot be earlier than start date.'}), 400

    new_status = data.get('status', assignment.status)
    if new_status not in ('active', 'inactive'):
        return jsonify({'error': 'Status must be active or inactive.'}), 400

    if new_status == 'active':
        if emp.employment_status != 'active':
            return jsonify({'error': 'Cannot activate assignment for an inactive employee.'}), 400
        try:
            _validate_employee_workload(
                emp, allocated_workload, start_date, end_date, exclude_assignment_id=assignment.id
            )
        except ValueError as exc:
            return jsonify({'error': str(exc)}), 400

    assignment.effective_start_date = start_date
    assignment.effective_end_date = end_date
    assignment.allocated_workload = allocated_workload
    assignment.max_workload = max_workload
    assignment.status = new_status
    if 'is_primary' in data:
        assignment.is_primary = bool(data['is_primary'])
    if 'notes' in data:
        assignment.notes = (data['notes'] or '').strip() or None

    db.session.commit()
    payload = {'assignment': assignment.to_dict()}
    broadcast_event('assignment_updated', payload)
    return jsonify(payload), 200


@assignments_bp.route('/assignments/<int:assignment_id>/deactivate', methods=['POST'])
@token_required
def deactivate_assignment(assignment_id):
    assignment = EmployeeAssignment.query.get(assignment_id)
    if not assignment:
        return jsonify({'error': 'Assignment not found.'}), 404
    assignment.status = 'inactive'
    db.session.commit()
    payload = {'assignment': assignment.to_dict()}
    broadcast_event('assignment_updated', payload)
    return jsonify(payload), 200


# ---------------- OPERATING / WORKING RULES ----------------

@assignments_bp.route('/working-rules', methods=['GET'])
@token_required
def list_working_rules():
    brand_id = request.args.get('brand_id')
    process_id = request.args.get('process_id')
    status = request.args.get('status')

    query = OperatingRule.query
    if status:
        query = query.filter(OperatingRule.status == status)
    rules = query.order_by(OperatingRule.id.desc()).all()

    if brand_id:
        b_id = int(brand_id)
        rules = [r for r in rules if r.brand_process and r.brand_process.brand_id == b_id]
    if process_id:
        p_id = int(process_id)
        rules = [r for r in rules if r.brand_process and r.brand_process.process_id == p_id]

    return jsonify({'working_rules': [r.to_dict() for r in rules]}), 200


@assignments_bp.route('/working-rules', methods=['POST'])
@token_required
def create_working_rule():
    data = request.get_json(silent=True) or {}
    bp_id = data.get('brand_process_id')
    brand_id = data.get('brand_id')
    process_id = data.get('process_id')

    bp = None
    if bp_id:
        bp = BrandProcess.query.get(int(bp_id))
    elif brand_id and process_id:
        bp = BrandProcess.query.filter_by(brand_id=int(brand_id), process_id=int(process_id)).first()
        if not bp:
            bp = BrandProcess(brand_id=int(brand_id), process_id=int(process_id), status='active')
            db.session.add(bp)
            db.session.flush()

    if not bp:
        return jsonify({'error': 'Valid brand and process selection is required.'}), 400

    try:
        start_date = parse_date(
            data.get('effective_start_date') or date.today().isoformat(), 'effective_start_date', required=True
        )
        end_date = parse_date(data.get('effective_end_date'), 'effective_end_date', required=False)
        min_coverage = parse_int(data.get('min_coverage', 1), 'min_coverage', min_val=0, max_val=50, required=True)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if end_date and end_date < start_date:
        return jsonify({'error': 'Effective end date cannot be earlier than start date.'}), 400

    rule = OperatingRule(
        brand_process_id=bp.id,
        mon=bool(data.get('mon', True)),
        tue=bool(data.get('tue', True)),
        wed=bool(data.get('wed', True)),
        thu=bool(data.get('thu', True)),
        fri=bool(data.get('fri', True)),
        sat=bool(data.get('sat', True)),
        sun=bool(data.get('sun', False)),
        works_on_public_holidays=bool(data.get('works_on_public_holidays', False)),
        min_coverage=min_coverage,
        effective_start_date=start_date,
        effective_end_date=end_date,
        status='active',
    )
    db.session.add(rule)
    db.session.flush()

    weekday_cov = data.get('weekday_coverage') or {}
    for dow_str, cov_val in weekday_cov.items():
        if cov_val is None or cov_val == '':
            continue
        dow = int(dow_str)
        if 0 <= dow <= 6:
            db.session.add(
                CoverageRequirement(
                    operating_rule_id=rule.id,
                    day_of_week=dow,
                    min_coverage=int(cov_val),
                )
            )

    db.session.commit()
    payload = {'working_rule': rule.to_dict()}
    broadcast_event('working_rule_updated', payload)
    return jsonify(payload), 201


@assignments_bp.route('/working-rules/<int:rule_id>', methods=['PUT'])
@token_required
def update_working_rule(rule_id):
    rule = OperatingRule.query.get(rule_id)
    if not rule:
        return jsonify({'error': 'Working rule not found.'}), 404

    data = request.get_json(silent=True) or {}
    for day_col in ('mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun', 'works_on_public_holidays'):
        if day_col in data:
            setattr(rule, day_col, bool(data[day_col]))

    try:
        if 'min_coverage' in data:
            rule.min_coverage = parse_int(data['min_coverage'], 'min_coverage', min_val=0, max_val=50, required=True)
        if 'effective_start_date' in data:
            rule.effective_start_date = parse_date(data['effective_start_date'], 'effective_start_date', required=True)
        if 'effective_end_date' in data:
            rule.effective_end_date = parse_date(data['effective_end_date'], 'effective_end_date', required=False)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if rule.effective_end_date and rule.effective_end_date < rule.effective_start_date:
        return jsonify({'error': 'Effective end date cannot be earlier than start date.'}), 400

    if 'status' in data and data['status'] in ('active', 'inactive'):
        rule.status = data['status']

    if 'weekday_coverage' in data and isinstance(data['weekday_coverage'], dict):
        CoverageRequirement.query.filter_by(operating_rule_id=rule.id).delete(synchronize_session=False)
        for dow_str, cov_val in data['weekday_coverage'].items():
            if cov_val is None or cov_val == '':
                continue
            dow = int(dow_str)
            if 0 <= dow <= 6:
                db.session.add(
                    CoverageRequirement(
                        operating_rule_id=rule.id,
                        day_of_week=dow,
                        min_coverage=int(cov_val),
                    )
                )

    db.session.commit()
    payload = {'working_rule': rule.to_dict()}
    broadcast_event('working_rule_updated', payload)
    return jsonify(payload), 200
