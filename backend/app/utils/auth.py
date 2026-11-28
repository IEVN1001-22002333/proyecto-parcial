from functools import wraps
import jwt
from flask import request, jsonify, g
from app.config import Config


def token_required(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        header = request.headers.get("Authorization", "")
        if not header.startswith("Bearer "):
            return jsonify({"error": "Token requerido"}), 401
        token = header.split(" ", 1)[1]
        try:
            payload = jwt.decode(token, Config.JWT_SECRET, algorithms=["HS256"])
        except jwt.PyJWTError:
            return jsonify({"error": "Token inválido o vencido"}), 401
        g.usuario_id = int(payload["sub"])
        g.rol = payload["rol"]
        return func(*args, **kwargs)
    return wrapper


def admin_required(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        if g.rol != "admin":
            return jsonify({"error": "Solo administradores"}), 403
        return func(*args, **kwargs)
    return token_required(wrapper)
