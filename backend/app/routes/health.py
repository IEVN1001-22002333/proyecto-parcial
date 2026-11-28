from flask import Blueprint, jsonify
from app.db import fetch_one
from app.config import Config

health_bp = Blueprint("health", __name__)


@health_bp.route("/health")
def health():
    return jsonify({"status": "ok"})


@health_bp.route("/health/db")
def health_db():
    try:
        fetch_one("SELECT 1 AS ok")
        return jsonify({"status": "ok", "db": "conectada"})
    except Exception as error:
        return jsonify({"status": "error", "detalle": str(error)}), 500


@health_bp.route("/health/fotos")
def health_fotos():
    carpeta = Config.UPLOAD_DIR
    return jsonify({
        "carpeta": str(carpeta),
        "existe": carpeta.exists(),
        "archivos": len(list(carpeta.iterdir())) if carpeta.exists() else 0,
        "copias_extra": [str(c) for c in Config.UPLOAD_DIRS_EXTRA],
    })
