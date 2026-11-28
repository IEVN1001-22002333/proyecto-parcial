from app import create_app
from app.config import Config
from app.utils.fotos import sincronizar_fotos

app = create_app()

if __name__ == "__main__":
    print(f"Fotos se guardan en: {Config.UPLOAD_DIR}")
    for extra in Config.UPLOAD_DIRS_EXTRA:
        print(f"  y se copian a: {extra}")
    sincronizar_fotos()
    # host 0.0.0.0 -> accesible desde otros dispositivos de la red (celular, otra PC)
    app.run(debug=True, host="0.0.0.0", port=5000)
