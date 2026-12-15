import os

import click
import pymysql
from flask import Flask, jsonify, render_template, request

app = Flask(__name__)


def connect_database():
    settings = {
        "host": os.environ.get("DB_HOST"),
        "user": os.environ.get("DB_USER"),
        "password": os.environ.get("DB_PASSWORD"),
        "database": os.environ.get("DB_NAME"),
    }
    if not all(settings.values()):
        raise RuntimeError("Database settings are incomplete")
    return pymysql.connect(
        **settings,
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,
        connect_timeout=5,
    )


@app.cli.command("init-db")
def init_db():
    with connect_database() as connection:
        with connection.cursor() as cursor:
            cursor.execute(
                "CREATE TABLE IF NOT EXISTS records "
                "(id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(255) NOT NULL)"
            )
        connection.commit()
    click.echo("Database initialized")


@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/")
def index():
    return render_template("index.html")


@app.route("/records", methods=["GET", "POST"])
def records():
    if request.method == "POST":
        payload = request.get_json(silent=True)
        name = payload.get("name") if isinstance(payload, dict) else None
        if not isinstance(name, str) or not name.strip() or len(name.strip()) > 255:
            return jsonify(error="Name must contain 1 to 255 characters"), 400
        name = name.strip()

    try:
        with connect_database() as connection:
            with connection.cursor() as cursor:
                if request.method == "GET":
                    cursor.execute("SELECT id, name FROM records ORDER BY id")
                    return jsonify(cursor.fetchall())
                cursor.execute("INSERT INTO records (name) VALUES (%s)", (name,))
                record_id = cursor.lastrowid
            connection.commit()
    except (RuntimeError, pymysql.MySQLError):
        app.logger.exception("Database operation failed")
        return jsonify(error="Database unavailable"), 503

    return jsonify(id=record_id, name=name), 201