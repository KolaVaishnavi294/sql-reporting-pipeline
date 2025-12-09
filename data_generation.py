import pandas as pd
import faker
import random
from datetime import datetime, timedelta

fake = faker.Faker()

# Generate Users
def generate_users(n=50000):
    users = []
    for i in range(1, n+1):
        users.append({
            "user_id": i,
            "first_name": fake.first_name(),
            "last_name": fake.last_name(),
            "email": fake.unique.email(),
            "signup_date": fake.date_between(start_date='-2y', end_date='today'),
            "country": fake.country()
        })
    return pd.DataFrame(users)

# Generate Products
def generate_products(n=50000):
    categories = ['Electronics', 'Clothing', 'Books', 'Home', 'Sports']
    products = []
    for i in range(1, n+1):
        products.append({
            "product_id": i,
            "product_name": fake.word().title(),
            "category": random.choice(categories),
            "price": round(random.uniform(5, 500), 2),
            "stock_quantity": random.randint(10, 1000)
        })
    return pd.DataFrame(products)

# Generate Orders
def generate_orders(users_df, products_df, n=50000):
    orders = []
    for i in range(1, n+1):
        user = users_df.sample(1).iloc[0]
        product = products_df.sample(1).iloc[0]
        quantity = random.randint(1, 5)
        total_amount = round(quantity * product['price'], 2)
        orders.append({
            "order_id": i,
            "user_id": user['user_id'],
            "product_id": product['product_id'],
            "quantity": quantity,
            "order_date": fake.date_between(start_date=user['signup_date'], end_date='today'),
            "total_amount": total_amount
        })
    return pd.DataFrame(orders)

# Generate Data
print("Generating data... (may take a few minutes)")
users_df = generate_users()
products_df = generate_products()
orders_df = generate_orders(users_df, products_df)

# Save CSV
users_df.to_csv("users.csv", index=False)
products_df.to_csv("products.csv", index=False)
orders_df.to_csv("orders.csv", index=False)
print("Data generated and saved as CSV.")
