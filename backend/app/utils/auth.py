from datetime import datetime, timedelta, timezone
from functools import wraps
import jwt
from flask import current_app, g, jsonify, request
from app.models.user import User


def generate_token(user: User) -> str:
    now = datetime.now(timezone.utc)
    hours = current_app.config.get('JWT_EXPIRATION_HOURS', 24)
    payload = {
        'sub': str(user.id),
        'email': user.email,
        'name': user.name,
        'role': user.role,
        'iat': now,
        'exp': now + timedelta(hours=hours),
    }
    return jwt.encode(payload, current_app.config['JWT_SECRET_KEY'], algorithm='HS256')


def decode_token(token: str) -> dict | None:
    try:
        return jwt.decode(token, current_app.config['JWT_SECRET_KEY'], algorithms=['HS256'])
    except jwt.PyJWTError:
        return None


def token_required(fn):
    @wraps(fn)
    def wrapper(*args, **kwargs):
        auth_header = request.headers.get('Authorization', '')
        token = None
        if auth_header.startswith('Bearer '):
            token = auth_header[7:].strip()
        elif request.args.get('token'):
            token = request.args.get('token').strip()

        if not token:
            return jsonify({'error': 'Authentication required. Please log in.'}), 401

        payload = decode_token(token)
        if not payload:
            return jsonify({'error': 'Invalid or expired authentication token.'}), 401

        user = User.query.get(int(payload['sub']))
        if not user or not user.is_active:
            return jsonify({'error': 'User account is inactive or no longer exists.'}), 401

        g.current_user = user
        return fn(*args, **kwargs)

    return wrapper
