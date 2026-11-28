import shutil
from app.config import Config


def guardar_foto(archivo, nombre):
    """Guarda la foto en frontend/public/fotos y en las copias extra (dist)."""
    Config.UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    destino = Config.UPLOAD_DIR / nombre
    archivo.save(destino)
    for carpeta in Config.UPLOAD_DIRS_EXTRA:
        try:
            carpeta.mkdir(parents=True, exist_ok=True)
            shutil.copy2(destino, carpeta / nombre)
        except OSError as error:
            print(f"No se pudo copiar la foto a {carpeta}: {error}")


def sincronizar_fotos():
    """Copia a las carpetas extra las fotos que les falten (útil tras un nuevo ng build)."""
    if not Config.UPLOAD_DIR.exists():
        return
    for carpeta in Config.UPLOAD_DIRS_EXTRA:
        try:
            carpeta.mkdir(parents=True, exist_ok=True)
            for origen in Config.UPLOAD_DIR.iterdir():
                if origen.is_file() and not (carpeta / origen.name).exists():
                    shutil.copy2(origen, carpeta / origen.name)
        except OSError as error:
            print(f"No se pudo sincronizar fotos en {carpeta}: {error}")
