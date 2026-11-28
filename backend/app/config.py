import os
from pathlib import Path
from dotenv import load_dotenv

load_dotenv()

BASE_DIR = Path(__file__).resolve().parent.parent


def proyecto_frontend():
    """Carpeta del proyecto Angular (la que tiene angular.json)."""
    raiz = BASE_DIR.parent / "frontend"
    for proyecto in (raiz / "frontend", raiz):
        if (proyecto / "angular.json").exists():
            return proyecto
    return raiz


def carpeta_fotos():
    ruta = os.getenv("FOTOS_DIR")
    if ruta:
        return Path(ruta)
    return proyecto_frontend() / "public" / "fotos"


def carpetas_fotos_extra():
    """Otras copias donde también se guardan las fotos: la del build (dist), si ya existe,
    para que la PWA compilada las vea sin tener que volver a compilar."""
    extras = []
    browser = proyecto_frontend() / "dist" / "capn-checos" / "browser"
    if browser.exists():
        extras.append(browser / "fotos")
    for ruta in (os.getenv("FOTOS_EXTRA_DIRS") or "").split(os.pathsep):
        if ruta.strip():
            extras.append(Path(ruta.strip()))
    return extras


class Config:
    DB_HOST = os.getenv("DB_HOST", "localhost")
    DB_PORT = int(os.getenv("DB_PORT", "3306"))
    DB_USER = os.getenv("DB_USER", "root")
    DB_PASSWORD = os.getenv("DB_PASSWORD", "")
    DB_NAME = os.getenv("DB_NAME", "dashboard_muebles")
    JWT_SECRET = os.getenv("JWT_SECRET", "cambia_esta_clave")
    JWT_HOURS = int(os.getenv("JWT_HOURS", "8"))
    COSTO_ARMADO = float(os.getenv("COSTO_ARMADO", "500"))
    UPLOAD_DIR = carpeta_fotos()
    UPLOAD_DIRS_EXTRA = carpetas_fotos_extra()
    METAS = {
        "visitas": 12000,
        "conversion": 1.0,
        "cac": 450,
        "seguidores": 1000,
        "pedidos": 120,
        "ingresos": 660000,
        "clientes": 300,
        "ticket": 5500,
    }