from datetime import date
from flask import Blueprint, jsonify, request
from sqlalchemy import or_
from app.extensions import db
from app.models.employee import Employee
from app.models.pod import Pod
from app.sockets.events import broadcast_event
from app.utils.auth import token_required
from app.utils.validators import is_valid_email, parse_date, parse_int

employees_bp = Blueprint('employees', __name__, url_prefix='/api/employees')


@employees_bp.route('', methods=['GET'])
@token_required
def list_employees():
    search = (request.args.get('search') or '').strip()
    pod_id = request.args.get('pod_id')
    status = request.args.get('status')

    query = Employee.query
    if search:
        like_term = f'%{search}%'
        query = query.filter(
            or_(
                Employee.name.ilike(like_term),
                Employee.employee_code.ilike(like_term),
                Employee.email.ilike(like_term),
                Employee.designation.ilike(like_term),
            )
        )
    if pod_id:
        query = query.filter(Employee.pod_id == int(pod_id))
    if status:
        query = query.filter(Employee.employment_status == status)

    employees = query.order_by(Employee.employee_code.asc()).all()
    return jsonify({'employees': [e.to_dict() for e in employees], 'total': len(employees)}), 200


@employees_bp.route('/<int:employee_id>', methods=['GET'])
@token_required
def get_employee(employee_id):
    emp = Employee.query.get(employee_id)
    if not emp:
        return jsonify({'error': 'Employee not found.'}), 404
    return jsonify({'employee': emp.to_dict(include_details=True)}), 200


@employees_bp.route('', methods=['POST'])
@token_required
def create_employee():
    data = request.get_json(silent=True) or {}
    employee_code = (data.get('employee_code') or '').strip()
    name = (data.get('name') or '').strip()
    email = (data.get('email') or '').strip().lower()
    contact_number = (data.get('contact_number') or '').strip()
    designation = (data.get('designation') or '').strip()
    pod_id = data.get('pod_id')
    status = (data.get('employment_status') or 'active').strip().lower()

    if not employee_code or not name or not email or not designation:
        return jsonify({'error': 'Employee ID, name, email, and designation are required.'}), 400
    if not is_valid_email(email):
        return jsonify({'error': 'Please provide a valid email address.'}), 400
    if status not in ('active', 'inactive'):
        return jsonify({'error': 'Employment status must be active or inactive.'}), 400

    if Employee.query.filter_by(employee_code=employee_code).first():
        return jsonify({'error': f'Employee ID "{employee_code}" already exists.'}), 409
    if Employee.query.filter_by(email=email).first():
        return jsonify({'error': f'Email "{email}" is already registered.'}), 409

    try:
        joining_date = parse_date(data.get('joining_date') or date.today().isoformat(), 'joining_date', required=True)
        last_working_date = parse_date(data.get('last_working_date'), 'last_working_date', required=False)
        max_workload = parse_int(
            data.get('default_max_workload', 100), 'default_max_workload', min_val=10, max_val=200, required=True
        )
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if last_working_date and last_working_date < joining_date:
        return jsonify({'error': 'Last working date cannot be earlier than joining date.'}), 400

    if pod_id:
        pod = Pod.query.get(int(pod_id))
        if not pod:
            return jsonify({'error': 'Selected pod does not exist.'}), 404

    emp = Employee(
        employee_code=employee_code,
        name=name,
        email=email,
        contact_number=contact_number,
        designation=designation,
        pod_id=int(pod_id) if pod_id else None,
        joining_date=joining_date,
        last_working_date=last_working_date,
        employment_status=status,
        default_max_workload=max_workload,
    )
    db.session.add(emp)
    db.session.commit()

    payload = {'employee': emp.to_dict()}
    broadcast_event('employee_created', payload)
    return jsonify(payload), 201


@employees_bp.route('/<int:employee_id>', methods=['PUT'])
@token_required
def update_employee(employee_id):
    emp = Employee.query.get(employee_id)
    if not emp:
        return jsonify({'error': 'Employee not found.'}), 404

    data = request.get_json(silent=True) or {}

    if 'employee_code' in data:
        code = (data['employee_code'] or '').strip()
        if not code:
            return jsonify({'error': 'Employee ID cannot be empty.'}), 400
        dup = Employee.query.filter(Employee.employee_code == code, Employee.id != emp.id).first()
        if dup:
            return jsonify({'error': f'Employee ID "{code}" already exists.'}), 409
        emp.employee_code = code

    if 'name' in data:
        name = (data['name'] or '').strip()
        if not name:
            return jsonify({'error': 'Employee name cannot be empty.'}), 400
        emp.name = name

    if 'email' in data:
        email = (data['email'] or '').strip().lower()
        if not is_valid_email(email):
            return jsonify({'error': 'Please provide a valid email address.'}), 400
        dup = Employee.query.filter(Employee.email == email, Employee.id != emp.id).first()
        if dup:
            return jsonify({'error': f'Email "{email}" already exists.'}), 409
        emp.email = email

    if 'contact_number' in data:
        emp.contact_number = (data['contact_number'] or '').strip()

    if 'designation' in data:
        designation = (data['designation'] or '').strip()
        if not designation:
            return jsonify({'error': 'Designation cannot be empty.'}), 400
        emp.designation = designation

    if 'pod_id' in data:
        if data['pod_id'] is None or data['pod_id'] == '':
            emp.pod_id = None
        else:
            pod = Pod.query.get(int(data['pod_id']))
            if not pod:
                return jsonify({'error': 'Selected pod does not exist.'}), 404
            emp.pod_id = pod.id

    try:
        if 'joining_date' in data:
            emp.joining_date = parse_date(data['joining_date'], 'joining_date', required=True)
        if 'last_working_date' in data:
            emp.last_working_date = parse_date(data['last_working_date'], 'last_working_date', required=False)
        if 'default_max_workload' in data:
            emp.default_max_workload = parse_int(
                data['default_max_workload'], 'default_max_workload', min_val=10, max_val=200, required=True
            )
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    if emp.last_working_date and emp.last_working_date < emp.joining_date:
        return jsonify({'error': 'Last working date cannot be earlier than joining date.'}), 400

    prev_status = emp.employment_status
    if 'employment_status' in data:
        status = (data['employment_status'] or '').strip().lower()
        if status not in ('active', 'inactive'):
            return jsonify({'error': 'Employment status must be active or inactive.'}), 400
        emp.employment_status = status

    db.session.commit()
    payload = {'employee': emp.to_dict()}
    if prev_status == 'active' and emp.employment_status == 'inactive':
        broadcast_event('employee_deactivated', payload)
    else:
        broadcast_event('employee_updated', payload)
    return jsonify(payload), 200


@employees_bp.route('/<int:employee_id>/deactivate', methods=['POST'])
@token_required
def deactivate_employee(employee_id):
    emp = Employee.query.get(employee_id)
    if not emp:
        return jsonify({'error': 'Employee not found.'}), 404

    data = request.get_json(silent=True) or {}
    emp.employment_status = 'inactive'
    if data.get('last_working_date'):
        try:
            emp.last_working_date = parse_date(data['last_working_date'], 'last_working_date')
        except ValueError as exc:
            return jsonify({'error': str(exc)}), 400
    elif emp.last_working_date is None:
        emp.last_working_date = date.today()

    # Soft-deactivate future active assignments if requested, preserving historical rosters
    if data.get('deactivate_assignments', True):
        for a in emp.assignments:
            if a.status == 'active':
                a.status = 'inactive'

    db.session.commit()
    payload = {'employee': emp.to_dict()}
    broadcast_event('employee_deactivated', payload)
    broadcast_event('assignment_updated', {'employee_id': emp.id})
    return jsonify(payload), 200


@employees_bp.route('/<int:employee_id>/activate', methods=['POST'])
@token_required
def activate_employee(employee_id):
    emp = Employee.query.get(employee_id)
    if not emp:
        return jsonify({'error': 'Employee not found.'}), 404

    emp.employment_status = 'active'
    emp.last_working_date = None
    db.session.commit()
    payload = {'employee': emp.to_dict()}
    broadcast_event('employee_updated', payload)
    return jsonify(payload), 200
