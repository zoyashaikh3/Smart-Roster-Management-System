from flask import Flask, jsonify
from flask_cors import CORS
from app.config import Config
from app.extensions import db, migrate, socketio


def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)

    cors_origins = app.config.get('CORS_ORIGINS', ['*'])
    CORS(
        app,
        resources={r'/api/*': {'origins': cors_origins}},
        supports_credentials=True,
    )

    db.init_app(app)
    migrate.init_app(app, db)

    # Import models so SQLAlchemy / Alembic registers all tables
    from app import models  # noqa: F401
    from app.sockets import events  # noqa: F401

    socketio.init_app(
        app,
        cors_allowed_origins=cors_origins if cors_origins else '*',
        async_mode=app.config.get('SOCKETIO_ASYNC_MODE', 'threading'),
    )

    # Register blueprints
    from app.routes.auth import auth_bp
    from app.routes.dashboard import dashboard_bp
    from app.routes.employees import employees_bp
    from app.routes.pods import pods_bp
    from app.routes.brands import brands_bp
    from app.routes.processes import processes_bp
    from app.routes.assignments import assignments_bp
    from app.routes.availability import availability_bp
    from app.routes.rosters import rosters_bp
    from app.routes.conflicts import conflicts_bp

    app.register_blueprint(auth_bp)
    app.register_blueprint(dashboard_bp)
    app.register_blueprint(employees_bp)
    app.register_blueprint(pods_bp)
    app.register_blueprint(brands_bp)
    app.register_blueprint(processes_bp)
    app.register_blueprint(assignments_bp)
    app.register_blueprint(availability_bp)
    app.register_blueprint(rosters_bp)
    app.register_blueprint(conflicts_bp)

    @app.route('/api/health', methods=['GET'])
    def health():
        try:
            db.session.execute(db.text('SELECT 1'))
            db_ok = True
        except Exception:
            db_ok = False
        return jsonify({'status': 'ok' if db_ok else 'degraded', 'database': db_ok}), 200 if db_ok else 503

    @app.errorhandler(404)
    def not_found(_err):
        return jsonify({'error': 'Requested resource was not found.'}), 404

    @app.errorhandler(500)
    def internal_error(_err):
        db.session.rollback()
        return jsonify({'error': 'An unexpected server error occurred.'}), 500

    return app
