import json
import os
import subprocess
import sys

import boto3


def load_database_credentials():
    client = boto3.client("secretsmanager", region_name=os.environ["AWS_REGION"])
    response = client.get_secret_value(SecretId=os.environ["DB_SECRET_ARN"])
    credentials = json.loads(response["SecretString"])
    username = credentials.get("username")
    password = credentials.get("password")
    if not isinstance(username, str) or not username or not isinstance(password, str) or not password:
        raise ValueError("Database secret must contain a username and password")
    return username, password


def main():
    username, password = load_database_credentials()
    os.environ["DB_USER"] = username
    os.environ["DB_PASSWORD"] = password
    subprocess.run(
        [sys.executable, "-m", "flask", "--app", "app", "init-db"],
        check=True,
    )
    os.execv(
        sys.executable,
        [sys.executable, "-m", "gunicorn", "--bind", "0.0.0.0:8000", "app:app"],
    )


if __name__ == "__main__":
    main()