import os
import sys
import psycopg2
from psycopg2.extensions import ISOLATION_LEVEL_AUTOCOMMIT
import pytest

BACKEND_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if BACKEND_DIR not in sys.path:
    sys.path.insert(0, BACKEND_DIR)

from app import create_app
from app.config import Config
from app.extensions import db
from app.models.user import User


TEST_DB_NAME = 'smart_roster_test_db'
TEST_DB_URI = f'postgresql+psycopg2://postgres:Zoya%40123@localhost:5432/{TEST_DB_NAME}'


def _ensure_test_database():
    conn = psycopg2.connect(
        dbname='postgres',
        user='postgres',
        password=os.environ.get('PG_TEST_PASSWORD', 'Zoya@123'),
        host='localhost',
        port=5432,
    )
    conn.set_isolation_level(ISOLATION_LEVEL_AUTOCOMMIT)
    cur = conn.cursor()
    cur.execute('SELECT 1 FROM pg_database WHERE datname = %s', (TEST_DB_NAME,))
    if not cur.fetchone():
        cur.execute(f'CREATE DATABASE {TEST_DB_NAME}')
    cur.close()
    conn.close()


class PytestConfig(Config):
    TESTING = True
    SQLALCHEMY_DATABASE_URI = os.environ.get('TEST_DATABASE_URL', TEST_DB_URI)
    SOCKETIO_ASYNC_MODE = 'threading'


@pytest.fixture(scope='session')
def app():
    _ensure_test_database()
    application = create_app(PytestConfig)
    with application.app_context():
        db.drop_all()
        db.create_all()
    yield application
    with application.app_context():
        db.session.remove()


@pytest.fixture(autouse=True)
def clean_db(app):
    with app.app_context():
        for table in reversed(db.metadata.sorted_tables):
            db.session.execute(table.delete())
        admin = User(email='admin@datastraw.com', name='Operations Manager', role='operations_manager', is_active=True)
        admin.set_password('Admin@123')
        db.session.add(admin)
        db.session.commit()
        yield
        db.session.remove()


@pytest.fixture
def client(app):
    return app.test_client()


@pytest.fixture
def auth_headers(client):
    res = client.post('/api/auth/login', json={'email': 'admin@datastraw.com', 'password': 'Admin@123'})
    assert res.status_code == 200
    token = res.get_json()['token']
    return {'Authorization': f'Bearer {token}'}
