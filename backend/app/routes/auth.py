import secrets
import jwt
from flask import Blueprint, current_app, g, jsonify, request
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


@auth_bp.route('/neon-session', methods=['POST'])
def exchange_neon_session():
    """Verify a Neon Managed Better Auth JWT via JWKS and issue an app session token."""
    data = request.get_json(silent=True) or {}
    neon_token = (data.get('token') or '').strip()
    if not neon_token:
        return jsonify({'error': 'Neon Auth JWT token is required.'}), 400

    jwks_url = current_app.config.get('NEON_AUTH_JWKS_URL')
    if not jwks_url:
        return jsonify({'error': 'NEON_AUTH_JWKS_URL is not configured on the server.'}), 500

    try:
        jwk_client = jwt.PyJWKClient(jwks_url)
        signing_key = jwk_client.get_signing_key_from_jwt(neon_token)
        claims = jwt.decode(
            neon_token,
            signing_key.key,
            algorithms=['EdDSA', 'ES256', 'RS256'],
            options={'verify_aud': False},
        )
    except Exception:
        return jsonify({'error': 'Invalid or expired Neon Auth token.'}), 401

    email = (claims.get('email') or '').strip().lower()
    if not email:
        return jsonify({'error': 'Neon Auth token does not contain an email claim.'}), 400

    name = (claims.get('name') or email.split('@')[0]).strip()
    user = User.query.filter_by(email=email).first()
    if not user:
        user = User(email=email, name=name, role='operations_manager', is_active=True)
        user.set_password(secrets.token_urlsafe(32))
        db.session.add(user)
        db.session.commit()
    elif not user.is_active:
        return jsonify({'error': 'This account has been deactivated.'}), 403

    token = generate_token(user)
    return jsonify({'token': token, 'user': user.to_dict(), 'auth_provider': 'neon_auth'}), 200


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
