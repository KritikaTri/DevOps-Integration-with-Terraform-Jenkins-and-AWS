import os
import unittest
from unittest.mock import patch

from app import app


class AppTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_index_renders_records_interface(self):
        response = self.client.get("/")
        self.assertEqual(response.status_code, 200)
        self.assertIn(b"Records", response.data)
        self.assertIn(b"/static/app.js", response.data)

    def test_health_does_not_require_database(self):
        with patch.dict(os.environ, {}, clear=True):
            response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json(), {"status": "ok"})

    def test_missing_database_settings_returns_service_unavailable(self):
        with patch.dict(os.environ, {}, clear=True):
            response = self.client.get("/records")
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.get_json(), {"error": "Database unavailable"})

    def test_invalid_name_is_rejected(self):
        for value in (None, " ", "x" * 256, 123):
            with self.subTest(value=value):
                response = self.client.post("/records", json={"name": value})
                self.assertEqual(response.status_code, 400)

    @patch("app.connect_database")
    def test_records_can_be_listed_and_created(self, connect_database):
        connection = connect_database.return_value.__enter__.return_value
        cursor = connection.cursor.return_value.__enter__.return_value
        cursor.fetchall.return_value = [{"id": 1, "name": "Example"}]
        cursor.lastrowid = 1

        response = self.client.get("/records")
        self.assertEqual(response.get_json(), [{"id": 1, "name": "Example"}])

        response = self.client.post("/records", json={"name": " Example "})
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.get_json(), {"id": 1, "name": "Example"})
        cursor.execute.assert_called_with(
            "INSERT INTO records (name) VALUES (%s)", ("Example",)
        )
        connection.commit.assert_called_once()


if __name__ == "__main__":
    unittest.main()