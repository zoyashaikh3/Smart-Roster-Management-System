from flask import Blueprint, jsonify, request
from app.extensions import db
from app.models.conflict import RosterConflict
from app.models.user import utc_now
from app.sockets.events import broadcast_event
from app.utils.auth import token_required

conflicts_bp = Blueprint('conflicts', __name__, url_prefix='/api/conflicts')


@conflicts_bp.route('', methods=['GET'])
@token_required
def list_conflicts():
    roster_id = request.args.get('roster_id', type=int)
    severity = request.args.get('severity')
    resolution_status = request.args.get('resolution_status')
    conflict_type = request.args.get('conflict_type')
    brand_id = request.args.get('brand_id', type=int)
    process_id = request.args.get('process_id', type=int)

    query = RosterConflict.query
    if roster_id:
        query = query.filter_by(roster_id=roster_id)
    if severity:
        query = query.filter_by(severity=severity)
    if resolution_status:
        query = query.filter_by(resolution_status=resolution_status)
    if conflict_type:
        query = query.filter_by(conflict_type=conflict_type)
    if brand_id:
        query = query.filter_by(brand_id=brand_id)
    if process_id:
        query = query.filter_by(process_id=process_id)

    conflicts = query.order_by(
        RosterConflict.roster_id.desc(),
        RosterConflict.severity.asc(),
        RosterConflict.conflict_date.asc(),
        RosterConflict.id.asc(),
    ).all()
    return jsonify({'conflicts': [c.to_dict() for c in conflicts]}), 200


@conflicts_bp.route('/<int:conflict_id>', methods=['PUT'])
@token_required
def update_conflict_status(conflict_id):
    conflict = RosterConflict.query.get(conflict_id)
    if not conflict:
        return jsonify({'error': 'Conflict not found.'}), 404

    data = request.get_json(silent=True) or {}
    new_status = data.get('resolution_status')
    if new_status not in ('Open', 'Resolved', 'Acknowledged'):
        return jsonify({'error': 'resolution_status must be Open, Resolved, or Acknowledged.'}), 400

    # Hard conflicts cannot be manually marked Resolved without actually fixing the schedule and re-validating
    if conflict.severity == 'hard' and new_status == 'Resolved':
        return jsonify(
            {
                'error': (
                    'Hard constraint conflicts cannot be manually dismissed as Resolved. '
                    'Fix the roster entry or assign a backup and re-validate the roster.'
                )
            }
        ), 400

    conflict.resolution_status = new_status
    if new_status in ('Resolved', 'Acknowledged'):
        conflict.resolved_at = utc_now()
    else:
        conflict.resolved_at = None

    db.session.commit()
    payload = {'conflict': conflict.to_dict()}
    broadcast_event('roster_updated', {'roster_id': conflict.roster_id})
    return jsonify(payload), 200
