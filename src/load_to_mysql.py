import os
import pandas as pd
from sqlalchemy import create_engine, text

DB_HOST = os.getenv("DB_HOST", "mysql")
DB_PORT = os.getenv("DB_PORT", "3306")
DB_NAME = os.getenv("DB_NAME", "primeor_ecommerce_dw")
DB_USER = os.getenv("DB_USER", "primeor_user")
DB_PASSWORD = os.getenv("DB_PASSWORD", "PrimeorPass123!")

engine = create_engine(
    f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"
)


def parse_sheets_number(val):
    if pd.isna(val):
        return 0.0
    s = str(val).strip().strip('"').strip("'")
    if not s:
        return 0.0

    # Si contiene punto y coma a la vez
    if "." in s and "," in s:
        if s.rfind(".") > s.rfind(","):
            s = s.replace(",", "")
        else:
            s = s.replace(".", "").replace(",", ".")
    # Si solo contiene comas (ej. '408,00', '0,10', '36,036,00')
    elif "," in s:
        parts = s.split(",")
        if len(parts) == 2:
            s = f"{parts[0]}.{parts[1]}"
        else:
            if parts[-1] == "00" and len(parts[-2]) == 3:
                s = "".join(parts[:-2]) + "." + parts[-2]
            else:
                s = "".join(parts[:-1]) + "." + parts[-1]
    # Si solo contiene puntos y hay más de uno (ej. '1.648.00')
    elif "." in s:
        parts = s.split(".")
        if len(parts) > 2:
            s = "".join(parts[:-1]) + "." + parts[-1]

    return float(s)


print("1. Leyendo data/processed/dataset_cleaned.csv...")
df = pd.read_csv("data/processed/dataset_cleaned.csv")

for col in ["sales", "profit", "shipping_cost", "discount"]:
    df[col] = df[col].apply(parse_sheets_number)

df["quantity"] = df["quantity"].apply(parse_sheets_number).round().astype(int)
df["year"] = pd.to_numeric(df["year"], errors="raise").astype(int)

# Ajustar descuentos que quedaron escalados por formato si aplica
df.loc[df["discount"] > 1, "discount"] = df.loc[df["discount"] > 1, "discount"] / 1000.0

print("2. Limpiando stg_orders_raw antes de cargar...")
with engine.begin() as conn:
    conn.execute(text("TRUNCATE TABLE stg_orders_raw;"))

print(f"3. Insertando {len(df):,} filas en stg_orders_raw...")
df.to_sql("stg_orders_raw", con=engine, if_exists="append", index=False, chunksize=2000)

print("4. Poblando tablas normalizadas (3FN)...")
with engine.begin() as conn:
    conn.execute(text("""
        INSERT IGNORE INTO customers (customer_name, segment)
        SELECT DISTINCT customer_name, segment
        FROM stg_orders_raw;
    """))

    conn.execute(text("""
        INSERT IGNORE INTO locations (market, region, country, state)
        SELECT DISTINCT market, region, country, state
        FROM stg_orders_raw;
    """))

    conn.execute(text("""
        INSERT IGNORE INTO products (product_sku, product_name, category, sub_category)
        SELECT DISTINCT product_id, product_name, category, sub_category
        FROM stg_orders_raw;
    """))

    # Crear órdenes únicas combinando encabezado de pedido
    conn.execute(text("""
        INSERT INTO orders (
            order_code, customer_id, location_id,
            order_date, ship_date, ship_mode, order_priority, order_year
        )
        SELECT DISTINCT
            s.order_id,
            c.id,
            l.id,
            s.order_date,
            s.ship_date,
            s.ship_mode,
            s.order_priority,
            s.year
        FROM stg_orders_raw s
        JOIN customers c
          ON s.customer_name = c.customer_name AND s.segment = c.segment
        JOIN locations l
          ON s.market = l.market AND s.region = l.region
         AND s.country = l.country AND s.state = l.state;
    """))

    # Insertar las 51,271 líneas de detalle en order_items
    conn.execute(text("""
        INSERT INTO order_items (
            order_id, product_id, sales, quantity, discount, profit, shipping_cost
        )
        SELECT
            o.id,
            p.id,
            s.sales,
            s.quantity,
            s.discount,
            s.profit,
            s.shipping_cost
        FROM stg_orders_raw s
        JOIN customers c
          ON s.customer_name = c.customer_name AND s.segment = c.segment
        JOIN locations l
          ON s.market = l.market AND s.region = l.region
         AND s.country = l.country AND s.state = l.state
        JOIN orders o
          ON o.order_code = s.order_id
         AND o.customer_id = c.id
         AND o.location_id = l.id
         AND o.order_date = s.order_date
         AND o.ship_date = s.ship_date
         AND o.ship_mode = s.ship_mode
         AND o.order_priority = s.order_priority
         AND o.order_year = s.year
        JOIN products p
          ON p.product_sku = s.product_id
         AND p.product_name = s.product_name
         AND p.category = s.category
         AND p.sub_category = s.sub_category;
    """))

print("¡Carga y normalización completadas con éxito!")