from flask import Blueprint, g, jsonify, request
from app.extensions import db
from app.models.user import User
from app.utils.auth import generate_token, token_required

auth_bp = Blueprint('auth', __name__, url_prefix='/api/auth')


@auth_bp.route('/login', methods=['POST'])
def login():
    data = request.get_json(silent=True) or {}
    email = (data.get('email') or '').strip().lower()
    password = data.get('password') or ''

    if not email or not password:
        return jsonify({'error': 'Email and password are required.'}), 400

    user = User.query.filter_by(email=email).first()
    if not user or not user.check_password(password):
        return jsonify({'error': 'Invalid email or password.'}), 401

    if not user.is_active:
        return jsonify({'error': 'This account has been deactivated.'}), 403

    token = generate_token(user)
    return jsonify({'token': token, 'user': user.to_dict()}), 200


@auth_bp.route('/me', methods=['GET'])
@token_required
def get_me():
    return jsonify({'user': g.current_user.to_dict()}), 200


@auth_bp.route('/change-password', methods=['POST'])
@token_required
def change_password():
    data = request.get_json(silent=True) or {}
    current_password = data.get('current_password') or ''
    new_password = data.get('new_password') or ''

    if not current_password or len(new_password) < 6:
        return jsonify({'error': 'Current password and new password (min 6 chars) are required.'}), 400

    if not g.current_user.check_password(current_password):
        return jsonify({'error': 'Current password is incorrect.'}), 400

    g.current_user.set_password(new_password)
    db.session.commit()
    return jsonify({'message': 'Password updated successfully.'}), 200
