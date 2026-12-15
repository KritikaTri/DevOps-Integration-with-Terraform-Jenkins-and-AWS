import os
import sys
import unittest
from unittest.mock import patch

from deploy import start


class DeploymentTests(unittest.TestCase):
    @patch("deploy.start.boto3.client")
    def test_loads_credentials_from_configured_secret(self, create_client):
        client = create_client.return_value
        client.get_secret_value.return_value = {
            "SecretString": '{"username":"records_user","password":"example-value"}'
        }
        with patch.dict(os.environ, {"AWS_REGION": "eu-west-1", "DB_SECRET_ARN": "secret-id"}, clear=True):
            self.assertEqual(start.load_database_credentials(), ("records_user", "example-value"))
        create_client.assert_called_once_with("secretsmanager", region_name="eu-west-1")
        client.get_secret_value.assert_called_once_with(SecretId="secret-id")

    @patch("deploy.start.boto3.client")
    def test_rejects_missing_credentials(self, create_client):
        create_client.return_value.get_secret_value.return_value = {"SecretString": '{"username":"records_user"}'}
        with patch.dict(os.environ, {"AWS_REGION": "eu-west-1", "DB_SECRET_ARN": "secret-id"}, clear=True):
            with self.assertRaises(ValueError):
                start.load_database_credentials()

    @patch("deploy.start.os.execv")
    @patch("deploy.start.subprocess.run")
    @patch("deploy.start.load_database_credentials", return_value=("records_user", "example-value"))
    def test_initializes_database_before_starting_server(self, load_credentials, run_command, exec_server):
        with patch.dict(os.environ, {}, clear=True):
            start.main()
            self.assertEqual(os.environ["DB_USER"], "records_user")
            self.assertEqual(os.environ["DB_PASSWORD"], "example-value")
        run_command.assert_called_once_with(
            [sys.executable, "-m", "flask", "--app", "app", "init-db"], check=True
        )
        exec_server.assert_called_once_with(
            sys.executable,
            [sys.executable, "-m", "gunicorn", "--bind", "0.0.0.0:8000", "app:app"],
        )

    @patch("deploy.start.os.execv")
    @patch("deploy.start.subprocess.run", side_effect=start.subprocess.CalledProcessError(1, "flask"))
    @patch("deploy.start.load_database_credentials", return_value=("records_user", "example-value"))
    def test_server_does_not_start_when_database_initialization_fails(self, load_credentials, run_command, exec_server):
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaises(start.subprocess.CalledProcessError):
                start.main()
        exec_server.assert_not_called()


if __name__ == "__main__":
    unittest.main()