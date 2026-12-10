from flask import Blueprint, jsonify, request
from app.extensions import db
from app.models.brand import Brand
from app.models.process import BrandProcess, Process
from app.sockets.events import broadcast_event
from app.utils.auth import token_required

processes_bp = Blueprint('processes', __name__, url_prefix='/api')


@processes_bp.route('/processes', methods=['GET'])
@token_required
def list_processes():
    processes = Process.query.order_by(Process.process_code.asc()).all()
    return jsonify({'processes': [p.to_dict() for p in processes]}), 200


@processes_bp.route('/processes', methods=['POST'])
@token_required
def create_process():
    data = request.get_json(silent=True) or {}
    process_code = (data.get('process_code') or '').strip()
    name = (data.get('name') or '').strip()
    description = (data.get('description') or '').strip()
    incompatible_group = (data.get('incompatible_group') or '').strip() or None
    status = (data.get('status') or 'active').strip().lower()

    if not process_code or not name:
        return jsonify({'error': 'Process code and process name are required.'}), 400
    if Process.query.filter_by(process_code=process_code).first():
        return jsonify({'error': f'Process code "{process_code}" already exists.'}), 409
    if Process.query.filter_by(name=name).first():
        return jsonify({'error': f'Process "{name}" already exists.'}), 409

    proc = Process(
        process_code=process_code,
        name=name,
        description=description,
        incompatible_group=incompatible_group,
        status=status if status in ('active', 'inactive') else 'active',
    )
    db.session.add(proc)
    db.session.commit()

    payload = {'process': proc.to_dict()}
    broadcast_event('process_updated', payload)
    return jsonify(payload), 201


@processes_bp.route('/processes/<int:process_id>', methods=['PUT'])
@token_required
def update_process(process_id):
    proc = Process.query.get(process_id)
    if not proc:
        return jsonify({'error': 'Process not found.'}), 404

    data = request.get_json(silent=True) or {}
    if 'process_code' in data:
        code = (data['process_code'] or '').strip()
        if not code:
            return jsonify({'error': 'Process code cannot be empty.'}), 400
        if Process.query.filter(Process.process_code == code, Process.id != proc.id).first():
            return jsonify({'error': f'Process code "{code}" already exists.'}), 409
        proc.process_code = code

    if 'name' in data:
        name = (data['name'] or '').strip()
        if not name:
            return jsonify({'error': 'Process name cannot be empty.'}), 400
        if Process.query.filter(Process.name == name, Process.id != proc.id).first():
            return jsonify({'error': f'Process name "{name}" already exists.'}), 409
        proc.name = name

    if 'description' in data:
        proc.description = (data['description'] or '').strip()

    if 'incompatible_group' in data:
        proc.incompatible_group = (data['incompatible_group'] or '').strip() or None

    if 'status' in data and data['status'] in ('active', 'inactive'):
        proc.status = data['status']

    db.session.commit()
    payload = {'process': proc.to_dict()}
    broadcast_event('process_updated', payload)
    return jsonify(payload), 200


@processes_bp.route('/brand-processes', methods=['GET'])
@token_required
def list_brand_processes():
    brand_id = request.args.get('brand_id')
    process_id = request.args.get('process_id')
    query = BrandProcess.query
    if brand_id:
        query = query.filter_by(brand_id=int(brand_id))
    if process_id:
        query = query.filter_by(process_id=int(process_id))
    bps = query.order_by(BrandProcess.brand_id.asc(), BrandProcess.process_id.asc()).all()
    return jsonify({'brand_processes': [bp.to_dict() for bp in bps]}), 200


@processes_bp.route('/brand-processes', methods=['POST'])
@token_required
def create_brand_process():
    data = request.get_json(silent=True) or {}
    brand_id = data.get('brand_id')
    process_id = data.get('process_id')
    if not brand_id or not process_id:
        return jsonify({'error': 'brand_id and process_id are required.'}), 400

    brand = Brand.query.get(int(brand_id))
    proc = Process.query.get(int(process_id))
    if not brand or not proc:
        return jsonify({'error': 'Brand or Process not found.'}), 404

    existing = BrandProcess.query.filter_by(brand_id=brand.id, process_id=proc.id).first()
    if existing:
        if existing.status == 'inactive':
            existing.status = 'active'
            db.session.commit()
            payload = {'brand_process': existing.to_dict()}
            broadcast_event('process_updated', payload)
            broadcast_event('brand_updated', {'brand_id': brand.id})
            return jsonify(payload), 200
        return jsonify({'error': 'This process is already associated with the selected brand.'}), 409

    bp = BrandProcess(brand_id=brand.id, process_id=proc.id, status='active')
    db.session.add(bp)
    db.session.commit()

    payload = {'brand_process': bp.to_dict()}
    broadcast_event('process_updated', payload)
    broadcast_event('brand_updated', {'brand_id': brand.id})
    return jsonify(payload), 201


@processes_bp.route('/brand-processes/<int:bp_id>', methods=['PUT'])
@token_required
def update_brand_process(bp_id):
    bp = BrandProcess.query.get(bp_id)
    if not bp:
        return jsonify({'error': 'Brand-process association not found.'}), 404
    data = request.get_json(silent=True) or {}
    if 'status' in data and data['status'] in ('active', 'inactive'):
        bp.status = data['status']
    db.session.commit()
    payload = {'brand_process': bp.to_dict()}
    broadcast_event('process_updated', payload)
    broadcast_event('brand_updated', {'brand_id': bp.brand_id})
    return jsonify(payload), 200
