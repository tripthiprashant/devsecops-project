import os
import sqlite3
from flask import Flask, jsonify, request

app = Flask(__name__)
DB_PATH = os.environ.get("DB_PATH", "/data/products.db")
TABLE = "products"
FIELDS = ['name', 'price', 'stock']

def get_db():
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def initialize_db():
    with get_db() as conn:
        conn.execute("""
        CREATE TABLE IF NOT EXISTS products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price REAL NOT NULL,
            stock INTEGER,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
        """)

initialize_db()

@app.get("/")
def index():
    return jsonify(service="Product Service", message="Manage product and inventory records.", endpoints=["GET /health", "GET /api/products", "POST /api/products", "GET /api/products/<id>", "DELETE /api/products/<id>"])

@app.get("/health")
def health():
    try:
        with get_db() as conn:
            conn.execute("SELECT 1")
        return jsonify(status="healthy", service="product-service"), 200
    except sqlite3.Error:
        app.logger.exception("Health check failed")
        return jsonify(status="unhealthy"), 503

@app.get("/api/products")
def list_items():
    with get_db() as conn:
        rows = conn.execute("SELECT * FROM products ORDER BY id DESC").fetchall()
    return jsonify([dict(row) for row in rows])

@app.post("/api/products")
def create_item():
    payload = request.get_json(silent=True)
    if not isinstance(payload, dict):
        return jsonify(error="Request body must be a JSON object"), 400
    unknown = set(payload) - set(FIELDS)
    missing = [field for field in FIELDS if field not in payload]
    if unknown or missing:
        return jsonify(error="Invalid fields", missing=missing, unknown=sorted(unknown), allowed=FIELDS), 400
    values = [payload[field] for field in FIELDS]
    placeholders = ", ".join("?" for _ in FIELDS)
    columns = ", ".join(FIELDS)
    with get_db() as conn:
        cursor = conn.execute(
            "INSERT INTO products (" + columns + ") VALUES (" + placeholders + ")",
            values
        )
        row = conn.execute("SELECT * FROM products WHERE id = ?", (cursor.lastrowid,)).fetchone()
    return jsonify(dict(row)), 201

@app.get("/api/products/<int:item_id>")
def get_item(item_id):
    with get_db() as conn:
        row = conn.execute("SELECT * FROM products WHERE id = ?", (item_id,)).fetchone()
    if row is None:
        return jsonify(error="Record not found"), 404
    return jsonify(dict(row))

@app.delete("/api/products/<int:item_id>")
def delete_item(item_id):
    with get_db() as conn:
        cursor = conn.execute("DELETE FROM products WHERE id = ?", (item_id,))
    if cursor.rowcount == 0:
        return jsonify(error="Record not found"), 404
    return jsonify(message="Record deleted", id=item_id)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "5002")))
