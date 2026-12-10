from flask import Blueprint, jsonify, request
from app.extensions import db
from app.models.assignment import EmployeeAssignment, OperatingRule
from app.models.brand import Brand
from app.models.process import BrandProcess, Process
from app.sockets.events import broadcast_event
from app.utils.auth import token_required

brands_bp = Blueprint('brands', __name__, url_prefix='/api/brands')


@brands_bp.route('', methods=['GET'])
@token_required
def list_brands():
    status = request.args.get('status')
    query = Brand.query
    if status:
        query = query.filter_by(status=status)
    brands = query.order_by(Brand.brand_code.asc()).all()
    return jsonify({'brands': [b.to_dict(include_processes=True) for b in brands]}), 200


@brands_bp.route('/<int:brand_id>', methods=['GET'])
@token_required
def get_brand(brand_id):
    brand = Brand.query.get(brand_id)
    if not brand:
        return jsonify({'error': 'Brand not found.'}), 404

    bp_ids = [bp.id for bp in brand.brand_processes]
    assignments = (
        EmployeeAssignment.query.filter(EmployeeAssignment.brand_process_id.in_(bp_ids)).all() if bp_ids else []
    )
    rules = OperatingRule.query.filter(OperatingRule.brand_process_id.in_(bp_ids)).all() if bp_ids else []

    # Unique assigned employees
    emp_map = {}
    for a in assignments:
        if a.status == 'active' and a.employee:
            emp_map[a.employee_id] = a.employee.to_dict()

    data = brand.to_dict(include_processes=True)
    data['assigned_employees'] = list(emp_map.values())
    data['assignments'] = [a.to_dict() for a in assignments]
    data['operating_rules'] = [r.to_dict() for r in rules]
    return jsonify({'brand': data}), 200


@brands_bp.route('', methods=['POST'])
@token_required
def create_brand():
    data = request.get_json(silent=True) or {}
    brand_code = (data.get('brand_code') or '').strip()
    name = (data.get('name') or '').strip()
    description = (data.get('description') or '').strip()
    status = (data.get('status') or 'active').strip().lower()
    process_ids = data.get('process_ids') or []

    if not brand_code or not name:
        return jsonify({'error': 'Brand ID and brand name are required.'}), 400
    if Brand.query.filter_by(brand_code=brand_code).first():
        return jsonify({'error': f'Brand ID "{brand_code}" already exists.'}), 409
    if Brand.query.filter_by(name=name).first():
        return jsonify({'error': f'Brand name "{name}" already exists.'}), 409

    brand = Brand(
        brand_code=brand_code,
        name=name,
        description=description,
        status=status if status in ('active', 'inactive') else 'active',
    )
    db.session.add(brand)
    db.session.flush()

    for pid in process_ids:
        proc = Process.query.get(int(pid))
        if proc:
            db.session.add(BrandProcess(brand_id=brand.id, process_id=proc.id, status='active'))

    db.session.commit()
    payload = {'brand': brand.to_dict(include_processes=True)}
    broadcast_event('brand_created', payload)
    return jsonify(payload), 201


@brands_bp.route('/<int:brand_id>', methods=['PUT'])
@token_required
def update_brand(brand_id):
    brand = Brand.query.get(brand_id)
    if not brand:
        return jsonify({'error': 'Brand not found.'}), 404

    data = request.get_json(silent=True) or {}
    if 'brand_code' in data:
        code = (data['brand_code'] or '').strip()
        if not code:
            return jsonify({'error': 'Brand ID cannot be empty.'}), 400
        if Brand.query.filter(Brand.brand_code == code, Brand.id != brand.id).first():
            return jsonify({'error': f'Brand ID "{code}" already exists.'}), 409
        brand.brand_code = code

    if 'name' in data:
        name = (data['name'] or '').strip()
        if not name:
            return jsonify({'error': 'Brand name cannot be empty.'}), 400
        if Brand.query.filter(Brand.name == name, Brand.id != brand.id).first():
            return jsonify({'error': f'Brand name "{name}" already exists.'}), 409
        brand.name = name

    if 'description' in data:
        brand.description = (data['description'] or '').strip()

    if 'status' in data and data['status'] in ('active', 'inactive'):
        brand.status = data['status']

    db.session.commit()
    payload = {'brand': brand.to_dict(include_processes=True)}
    broadcast_event('brand_updated', payload)
    return jsonify(payload), 200


@brands_bp.route('/<int:brand_id>/deactivate', methods=['POST'])
@token_required
def deactivate_brand(brand_id):
    brand = Brand.query.get(brand_id)
    if not brand:
        return jsonify({'error': 'Brand not found.'}), 404

    brand.status = 'inactive'
    db.session.commit()
    payload = {'brand': brand.to_dict(include_processes=True)}
    broadcast_event('brand_updated', payload)
    return jsonify(payload), 200
