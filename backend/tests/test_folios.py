import unittest
from unittest.mock import patch

from app.services.pedidos_service import asignar_folio


class FolioTests(unittest.TestCase):
    @patch("app.services.pedidos_service.execute")
    @patch("app.services.pedidos_service.fetch_one")
    def test_uses_id_based_folio_when_available(self, fetch_one, execute):
        fetch_one.return_value = None
        self.assertEqual(asignar_folio(5), "#1005")
        execute.assert_called_once_with(
            "UPDATE pedidos SET folio = %s WHERE id = %s", ("#1005", 5)
        )

    @patch("app.services.pedidos_service.execute")
    @patch("app.services.pedidos_service.fetch_one")
    def test_skips_existing_folio(self, fetch_one, execute):
        fetch_one.side_effect = [{"id": 99}, None]
        self.assertEqual(asignar_folio(5), "#1006")
        self.assertEqual(fetch_one.call_count, 2)
        execute.assert_called_once_with(
            "UPDATE pedidos SET folio = %s WHERE id = %s", ("#1006", 5)
        )


if __name__ == "__main__":
    unittest.main()
