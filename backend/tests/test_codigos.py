"""Pruebas unitarias de asignación SKU sin conexión real a MySQL."""
import sys
import types
import unittest
from unittest.mock import patch

# Carga el módulo de códigos aislado: sus dependencias de base de datos se simulan.
# Así las pruebas no necesitan Flask, mysql-connector ni una base real.
from pathlib import Path

APP_DIR = Path(__file__).resolve().parents[1] / "app"
app_package = types.ModuleType("app")
app_package.__path__ = [str(APP_DIR)]
sys.modules["app"] = app_package

db_stub = types.ModuleType("app.db")
db_stub.execute = lambda *args, **kwargs: None
db_stub.fetch_all = lambda *args, **kwargs: []
sys.modules["app.db"] = db_stub

from app.utils.codigos import asignar_sku


class AsignarSkuTests(unittest.TestCase):
    @patch("app.utils.codigos.execute")
    @patch("app.utils.codigos.fetch_all")
    def test_producto_usa_prefijo_mu_y_id(self, fetch_all, execute):
        fetch_all.return_value = []
        self.assertEqual(asignar_sku("productos", 5), "MU-005")
        execute.assert_called_once_with(
            "UPDATE productos SET sku = %s WHERE id = %s", ("MU-005", 5)
        )
        fetch_all.assert_called_once_with(
            "SELECT sku FROM productos WHERE sku IS NOT NULL AND id <> %s", (5,)
        )

    @patch("app.utils.codigos.execute")
    @patch("app.utils.codigos.fetch_all")
    def test_materia_usa_prefijo_mp(self, fetch_all, execute):
        fetch_all.return_value = []
        self.assertEqual(asignar_sku("materias_primas", 12), "MP-012")
        execute.assert_called_once_with(
            "UPDATE materias_primas SET sku = %s WHERE id = %s", ("MP-012", 12)
        )

    @patch("app.utils.codigos.execute")
    @patch("app.utils.codigos.fetch_all")
    def test_salta_sku_ocupado_y_encuentra_siguiente(self, fetch_all, execute):
        fetch_all.return_value = [{"sku": "MU-005"}, {"sku": "MU-006"}]
        self.assertEqual(asignar_sku("productos", 5), "MU-007")
        execute.assert_called_once_with(
            "UPDATE productos SET sku = %s WHERE id = %s", ("MU-007", 5)
        )

    @patch("app.utils.codigos.execute")
    @patch("app.utils.codigos.fetch_all")
    def test_ignora_sku_null_y_saltea_codigo_ocupado(self, fetch_all, execute):
        fetch_all.return_value = [{"sku": None}, {"sku": "MP-009"}]
        self.assertEqual(asignar_sku("materias_primas", 9), "MP-010")
        execute.assert_called_once_with(
            "UPDATE materias_primas SET sku = %s WHERE id = %s", ("MP-010", 9)
        )

    def test_rechaza_tabla_fuera_de_lista_permitida(self):
        with self.assertRaises(KeyError):
            asignar_sku("usuarios", 1)


if __name__ == "__main__":
    unittest.main()
