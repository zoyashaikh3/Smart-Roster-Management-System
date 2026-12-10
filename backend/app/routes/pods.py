from flask import Blueprint, jsonify, request
from app.extensions import db
from app.models.employee import Employee
from app.models.pod import Pod
from app.sockets.events import broadcast_event
from app.utils.auth import token_required

pods_bp = Blueprint('pods', __name__, url_prefix='/api/pods')


def _validate_pod_lead(lead_employee_id: int | None, current_pod_id: int | None = None):
    if lead_employee_id is None:
        return None
    lead = Employee.query.get(lead_employee_id)
    if not lead:
        raise ValueError('Selected pod lead employee does not exist.')
    if lead.employment_status != 'active':
        raise ValueError('Pod lead must be an active employee.')
    existing_led = Pod.query.filter(
        Pod.lead_employee_id == lead_employee_id,
        Pod.status == 'active',
        Pod.id != (current_pod_id or 0),
    ).first()
    if existing_led:
        raise ValueError(
            f'{lead.name} is already leading "{existing_led.name}". One employee cannot simultaneously lead multiple active pods.'
        )
    return lead


@pods_bp.route('', methods=['GET'])
@token_required
def list_pods():
    pods = Pod.query.order_by(Pod.pod_code.asc()).all()
    return jsonify({'pods': [p.to_dict(include_employees=True) for p in pods]}), 200


@pods_bp.route('/<int:pod_id>', methods=['GET'])
@token_required
def get_pod(pod_id):
    pod = Pod.query.get(pod_id)
    if not pod:
        return jsonify({'error': 'Pod not found.'}), 404
    return jsonify({'pod': pod.to_dict(include_employees=True)}), 200


@pods_bp.route('', methods=['POST'])
@token_required
def create_pod():
    data = request.get_json(silent=True) or {}
    pod_code = (data.get('pod_code') or '').strip()
    name = (data.get('name') or '').strip()
    description = (data.get('description') or '').strip()
    lead_id = data.get('lead_employee_id')
    status = (data.get('status') or 'active').strip().lower()

    if not pod_code or not name:
        return jsonify({'error': 'Pod ID and pod name are required.'}), 400
    if Pod.query.filter_by(pod_code=pod_code).first():
        return jsonify({'error': f'Pod ID "{pod_code}" already exists.'}), 409
    if Pod.query.filter_by(name=name).first():
        return jsonify({'error': f'Pod name "{name}" already exists.'}), 409

    lead_int = int(lead_id) if lead_id else None
    try:
        lead = _validate_pod_lead(lead_int)
    except ValueError as exc:
        return jsonify({'error': str(exc)}), 400

    pod = Pod(
        pod_code=pod_code,
        name=name,
        description=description,
        lead_employee_id=lead_int,
        status=status if status in ('active', 'inactive') else 'active',
    )
    db.session.add(pod)
    db.session.flush()

    if lead and lead.pod_id is None:
        lead.pod_id = pod.id

    db.session.commit()
    payload = {'pod': pod.to_dict(include_employees=True)}
    broadcast_event('pod_updated', payload)
    return jsonify(payload), 201


@pods_bp.route('/<int:pod_id>', methods=['PUT'])
@token_required
def update_pod(pod_id):
    pod = Pod.query.get(pod_id)
    if not pod:
        return jsonify({'error': 'Pod not found.'}), 404

    data = request.get_json(silent=True) or {}
    if 'pod_code' in data:
        code = (data['pod_code'] or '').strip()
        if not code:
            return jsonify({'error': 'Pod ID cannot be empty.'}), 400
        if Pod.query.filter(Pod.pod_code == code, Pod.id != pod.id).first():
            return jsonify({'error': f'Pod ID "{code}" already exists.'}), 409
        pod.pod_code = code

    if 'name' in data:
        name = (data['name'] or '').strip()
        if not name:
            return jsonify({'error': 'Pod name cannot be empty.'}), 400
        if Pod.query.filter(Pod.name == name, Pod.id != pod.id).first():
            return jsonify({'error': f'Pod name "{name}" already exists.'}), 409
        pod.name = name

    if 'description' in data:
        pod.description = (data['description'] or '').strip()

    if 'status' in data and data['status'] in ('active', 'inactive'):
        pod.status = data['status']

    if 'lead_employee_id' in data:
        lead_int = int(data['lead_employee_id']) if data['lead_employee_id'] else None
        try:
            _validate_pod_lead(lead_int, current_pod_id=pod.id)
        except ValueError as exc:
            return jsonify({'error': str(exc)}), 400
        pod.lead_employee_id = lead_int

    db.session.commit()
    payload = {'pod': pod.to_dict(include_employees=True)}
    broadcast_event('pod_updated', payload)
    return jsonify(payload), 200


@pods_bp.route('/<int:pod_id>/employees', methods=['POST'])
@token_required
def manage_pod_employees(pod_id):
    pod = Pod.query.get(pod_id)
    if not pod:
        return jsonify({'error': 'Pod not found.'}), 404

    data = request.get_json(silent=True) or {}
    employee_id = data.get('employee_id')
    action = (data.get('action') or 'add').strip().lower()
    if not employee_id:
        return jsonify({'error': 'employee_id is required.'}), 400

    emp = Employee.query.get(int(employee_id))
    if not emp:
        return jsonify({'error': 'Employee not found.'}), 404

    if action == 'add':
        emp.pod_id = pod.id
    elif action == 'remove':
        if pod.lead_employee_id == emp.id:
            pod.lead_employee_id = None
        if emp.pod_id == pod.id:
            emp.pod_id = None
    else:
        return jsonify({'error': 'action must be add or remove.'}), 400

    db.session.commit()
    payload = {'pod': pod.to_dict(include_employees=True)}
    broadcast_event('pod_updated', payload)
    broadcast_event('employee_updated', {'employee': emp.to_dict()})
    return jsonify(payload), 200
