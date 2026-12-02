from datetime import date
from pathlib import Path
import sqlite3


ROOT = Path(__file__).resolve().parent
ORDER_DATE = date(2027, 6, 1)


def open_database():
    db = sqlite3.connect(ROOT / "tropa.db")
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys = ON")
    try:
        if not db.execute("SELECT 1 FROM sqlite_master WHERE name = 'products'").fetchone():
            script = (ROOT / "database" / "tropa.sql").read_text(encoding="utf-8")
            try:
                db.executescript(script)
            except sqlite3.OperationalError as error:
                db.rollback()
                if str(error) != "table roles already exists":
                    raise
    except (OSError, sqlite3.Error):
        db.close()
        raise
    return db


def get_catalog(db):
    return db.execute("""
        WITH sold_last_month AS (
            SELECT DISTINCT s.product_id
            FROM orders AS o
            JOIN order_items AS i ON i.order_id = o.id
            JOIN stock_items AS s ON s.id = i.stock_item_id
            WHERE o.order_date >= date(:day, 'start of month', '-1 month')
              AND o.order_date < date(:day, 'start of month')
        ),
        stock AS (
            SELECT product_id, SUM(available) AS available
            FROM stock_items
            GROUP BY product_id
        )
        SELECT p.id, p.article, p.name, p.manufacturer, p.material, p.image,
               c.name AS category, COALESCE(stock.available, 0) AS available,
               CASE WHEN sold.product_id IS NULL THEN (p.base_price_kopecks * 75 + 50) / 100
                    ELSE p.base_price_kopecks END AS price_kopecks
        FROM products AS p
        JOIN subcategories AS sub ON sub.id = p.subcategory_id
        JOIN categories AS c ON c.id = sub.category_id
        LEFT JOIN stock ON stock.product_id = p.id
        LEFT JOIN sold_last_month AS sold ON sold.product_id = p.id
        ORDER BY p.article
    """, {"day": ORDER_DATE.isoformat()}).fetchall()


def place_order(db, user_id, quantities):
    if not quantities:
        raise ValueError("В заказе нет товаров.")
    with db:
        db.execute("BEGIN IMMEDIATE")
        prices = {row["id"]: row["price_kopecks"] for row in get_catalog(db)}
        order = db.execute(
            "INSERT INTO orders (order_date, user_id) VALUES (?, ?)",
            (ORDER_DATE.isoformat(), user_id),
        )
        for stock_id, quantity in quantities.items():
            if type(quantity) is not int or quantity < 1:
                raise ValueError("Количество должно быть положительным целым числом.")
            stock = db.execute(
                "SELECT product_id, available FROM stock_items WHERE id = ?", (stock_id,)
            ).fetchone()
            if stock is None or quantity > stock["available"]:
                raise ValueError("Выбранного количества нет на складе.")
            db.execute(
                "UPDATE stock_items SET available = available - ? WHERE id = ?",
                (quantity, stock_id),
            )
            db.execute(
                "INSERT INTO order_items (order_id, stock_item_id, quantity, unit_price_kopecks) "
                "VALUES (?, ?, ?, ?)",
                (order.lastrowid, stock_id, quantity, prices[stock["product_id"]]),
            )
    return order.lastrowid
