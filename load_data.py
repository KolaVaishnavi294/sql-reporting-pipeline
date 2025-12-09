import duckdb
import pandas as pd

# Connect to DuckDB
conn = duckdb.connect('analytics.db')

# Load CSVs
users_df = pd.read_csv("users.csv")
products_df = pd.read_csv("products.csv")
orders_df = pd.read_csv("orders.csv")

# Users table
conn.execute("""
CREATE TABLE IF NOT EXISTS users (
    user_id INTEGER PRIMARY KEY,
    first_name VARCHAR,
    last_name VARCHAR,
    email VARCHAR,
    signup_date TIMESTAMP,
    country VARCHAR
);
""")
conn.execute("DELETE FROM users;")
conn.register('users_df', users_df)
conn.execute("INSERT INTO users SELECT * FROM users_df;")

# Products table
conn.execute("""
CREATE TABLE IF NOT EXISTS products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR,
    category VARCHAR,
    price DECIMAL,
    stock_quantity INTEGER
);
""")
conn.execute("DELETE FROM products;")
conn.register('products_df', products_df)
conn.execute("INSERT INTO products SELECT * FROM products_df;")

# Orders table
conn.execute("""
CREATE TABLE IF NOT EXISTS orders (
    order_id INTEGER PRIMARY KEY,
    user_id INTEGER REFERENCES users(user_id),
    product_id INTEGER REFERENCES products(product_id),
    quantity INTEGER,
    order_date TIMESTAMP,
    total_amount DECIMAL
);
""")
conn.execute("DELETE FROM orders;")
conn.register('orders_df', orders_df)
conn.execute("INSERT INTO orders SELECT * FROM orders_df;")

print("Data loaded into DuckDB successfully.")
