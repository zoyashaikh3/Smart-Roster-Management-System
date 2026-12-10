import os
from datetime import timedelta
from dotenv import load_dotenv

basedir = os.path.abspath(os.path.dirname(os.path.dirname(__file__)))
load_dotenv(os.path.join(basedir, '.env'))


class Config:
    SECRET_KEY = os.environ.get('SECRET_KEY', 'dev-secret-key-change-in-production')
    JWT_SECRET_KEY = os.environ.get('JWT_SECRET_KEY', SECRET_KEY)
    JWT_EXPIRATION_HOURS = int(os.environ.get('JWT_EXPIRATION_HOURS', 24))

    database_url = os.environ.get(
        'DATABASE_URL',
        'postgresql+psycopg2://postgres:Zoya%40123@localhost:5432/smart_roster_db',
    )
    # Render and Heroku sometimes provide postgres:// which SQLAlchemy 2.x rejects
    if database_url.startswith('postgres://'):
        database_url = database_url.replace('postgres://', 'postgresql+psycopg2://', 1)

    SQLALCHEMY_DATABASE_URI = database_url
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    SQLALCHEMY_ENGINE_OPTIONS = {
        'pool_pre_ping': True,
        'pool_recycle': 300,
    }

    FRONTEND_URL = os.environ.get('FRONTEND_URL', 'http://localhost:5173').strip().rstrip('/')
    raw_origins = os.environ.get('CORS_ORIGINS', FRONTEND_URL)
    CORS_ORIGINS = [origin.strip().rstrip('/') for origin in raw_origins.split(',') if origin.strip()]

    SOCKETIO_ASYNC_MODE = os.environ.get('SOCKETIO_ASYNC_MODE', 'threading')

    ADMIN_EMAIL = os.environ.get('ADMIN_EMAIL', 'admin@datastraw.com')
    ADMIN_PASSWORD = os.environ.get('ADMIN_PASSWORD', 'Admin@123')
    ADMIN_NAME = os.environ.get('ADMIN_NAME', 'Operations Manager')

    NEON_AUTH_BASE_URL = os.environ.get('NEON_AUTH_BASE_URL', '')
    NEON_AUTH_JWKS_URL = os.environ.get('NEON_AUTH_JWKS_URL', '')


class TestConfig(Config):
    TESTING = True
    SQLALCHEMY_DATABASE_URI = os.environ.get(
        'TEST_DATABASE_URL',
        Config.SQLALCHEMY_DATABASE_URI,
    )
    SOCKETIO_ASYNC_MODE = 'threading'
