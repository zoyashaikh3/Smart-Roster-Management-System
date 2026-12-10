from flask import request
from app.extensions import socketio


@socketio.on('connect')
def handle_connect(auth=None):
    # Clients connect to receive real-time synchronized database updates.
    return True


@socketio.on('disconnect')
def handle_disconnect():
    pass


def broadcast_event(event_name: str, payload: dict | None = None):
    """Broadcast a committed database event to all connected Socket.IO clients."""
    try:
        socketio.emit(event_name, payload or {}, namespace='/')
    except Exception:
        # Never break an API request if socket broadcast encounters a transient client error
        pass
