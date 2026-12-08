#!/usr/bin/env python3
"""Carrega os CSVs da Olist em um banco SQLite.

Uso:
    python3 scripts/load_data.py [--data data] [--db olist.db]

Os 9 CSVs precisam estar na pasta data/. Dá para baixar do Kaggle
(olistbr/brazilian-ecommerce) ou do espelho no GitHub
(olist/work-at-olist-data, pasta datasets/).

O script apaga o banco anterior, cria as tabelas, importa tudo e cria alguns
índices para as consultas em sql/ rodarem mais rápido. Campo vazio vira NULL.
CEP fica como TEXT para não perder o zero à esquerda.
"""

import argparse
import csv
import os
import sqlite3
import sys

# tabela -> (arquivo csv, [(coluna, tipo), ...])
TABLES = {
    "orders": ("olist_orders_dataset.csv", [
        ("order_id", "TEXT"),
        ("customer_id", "TEXT"),
        ("order_status", "TEXT"),
        ("order_purchase_timestamp", "TEXT"),
        ("order_approved_at", "TEXT"),
        ("order_delivered_carrier_date", "TEXT"),
        ("order_delivered_customer_date", "TEXT"),
        ("order_estimated_delivery_date", "TEXT"),
    ]),
    "order_items": ("olist_order_items_dataset.csv", [
        ("order_id", "TEXT"),
        ("order_item_id", "INTEGER"),
        ("product_id", "TEXT"),
        ("seller_id", "TEXT"),
        ("shipping_limit_date", "TEXT"),
        ("price", "REAL"),
        ("freight_value", "REAL"),
    ]),
    "order_payments": ("olist_order_payments_dataset.csv", [
        ("order_id", "TEXT"),
        ("payment_sequential", "INTEGER"),
        ("payment_type", "TEXT"),
        ("payment_installments", "INTEGER"),
        ("payment_value", "REAL"),
    ]),
    "order_reviews": ("olist_order_reviews_dataset.csv", [
        ("review_id", "TEXT"),
        ("order_id", "TEXT"),
        ("review_score", "INTEGER"),
        ("review_comment_title", "TEXT"),
        ("review_comment_message", "TEXT"),
        ("review_creation_date", "TEXT"),
        ("review_answer_timestamp", "TEXT"),
    ]),
    "customers": ("olist_customers_dataset.csv", [
        ("customer_id", "TEXT"),
        ("customer_unique_id", "TEXT"),
        ("customer_zip_code_prefix", "TEXT"),
        ("customer_city", "TEXT"),
        ("customer_state", "TEXT"),
    ]),
    # "lenght" está escrito errado mesmo, é assim que vem no CSV original
    "products": ("olist_products_dataset.csv", [
        ("product_id", "TEXT"),
        ("product_category_name", "TEXT"),
        ("product_name_lenght", "INTEGER"),
        ("product_description_lenght", "INTEGER"),
        ("product_photos_qty", "INTEGER"),
        ("product_weight_g", "REAL"),
        ("product_length_cm", "REAL"),
        ("product_height_cm", "REAL"),
        ("product_width_cm", "REAL"),
    ]),
    "sellers": ("olist_sellers_dataset.csv", [
        ("seller_id", "TEXT"),
        ("seller_zip_code_prefix", "TEXT"),
        ("seller_city", "TEXT"),
        ("seller_state", "TEXT"),
    ]),
    "geolocation": ("olist_geolocation_dataset.csv", [
        ("geolocation_zip_code_prefix", "TEXT"),
        ("geolocation_lat", "REAL"),
        ("geolocation_lng", "REAL"),
        ("geolocation_city", "TEXT"),
        ("geolocation_state", "TEXT"),
    ]),
    "product_category_name_translation": ("product_category_name_translation.csv", [
        ("product_category_name", "TEXT"),
        ("product_category_name_english", "TEXT"),
    ]),
}

# colunas usadas em JOIN nas consultas
INDEXES = [
    ("idx_orders_customer_id", "orders", "customer_id"),
    ("idx_orders_purchase", "orders", "order_purchase_timestamp"),
    ("idx_items_order_id", "order_items", "order_id"),
    ("idx_items_product_id", "order_items", "product_id"),
    ("idx_items_seller_id", "order_items", "seller_id"),
    ("idx_payments_order_id", "order_payments", "order_id"),
    ("idx_reviews_order_id", "order_reviews", "order_id"),
    ("idx_customers_unique_id", "customers", "customer_unique_id"),
    ("idx_products_category", "products", "product_category_name"),
]


def convert(value, col_type):
    """Converte o campo do CSV para o tipo da coluna. Vazio ou inválido vira None."""
    if value is None or value == "":
        return None
    if col_type == "INTEGER":
        try:
            return int(float(value))
        except ValueError:
            return None
    if col_type == "REAL":
        try:
            return float(value)
        except ValueError:
            return None
    return value


def main():
    parser = argparse.ArgumentParser(description="Carrega os CSVs da Olist em SQLite.")
    parser.add_argument("--data", default="data", help="pasta com os CSVs (padrão: data)")
    parser.add_argument("--db", default="olist.db", help="arquivo do banco (padrão: olist.db)")
    args = parser.parse_args()

    # caminhos relativos são resolvidos a partir da raiz do projeto,
    # então o script funciona de qualquer diretório
    project_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    data_dir = args.data if os.path.isabs(args.data) else os.path.join(project_root, args.data)
    db_path = args.db if os.path.isabs(args.db) else os.path.join(project_root, args.db)

    missing = [f for f, _ in TABLES.values() if not os.path.exists(os.path.join(data_dir, f))]
    if missing:
        print("Faltam arquivos CSV em", data_dir)
        for f in missing:
            print("  -", f)
        print("Baixe em https://github.com/olist/work-at-olist-data (pasta datasets/)")
        sys.exit(1)

    if os.path.exists(db_path):
        os.remove(db_path)

    conn = sqlite3.connect(db_path)
    # sem journal e sem fsync a carga fica bem mais rápida; como o banco
    # é recriado do zero a cada execução, não faz falta
    conn.execute("PRAGMA journal_mode = OFF")
    conn.execute("PRAGMA synchronous = OFF")
    cur = conn.cursor()

    for table, (filename, columns) in TABLES.items():
        col_names = [name for name, _ in columns]
        cols_def = ", ".join(f'"{name}" {ctype}' for name, ctype in columns)
        cols_list = ", ".join(f'"{name}"' for name in col_names)
        placeholders = ", ".join("?" for _ in col_names)

        cur.execute(f'CREATE TABLE "{table}" ({cols_def})')
        insert_sql = f'INSERT INTO "{table}" ({cols_list}) VALUES ({placeholders})'

        path = os.path.join(data_dir, filename)
        # utf-8-sig para ignorar o BOM, se o arquivo tiver
        # newline="" é necessário para o csv lidar com quebra de linha
        # dentro de campo (acontece nos comentários das avaliações)
        with open(path, newline="", encoding="utf-8-sig") as fh:
            reader = csv.DictReader(fh)
            batch, total = [], 0
            for row in reader:
                batch.append(tuple(convert(row.get(name), ctype) for name, ctype in columns))
                if len(batch) >= 5000:
                    cur.executemany(insert_sql, batch)
                    total += len(batch)
                    batch = []
            if batch:
                cur.executemany(insert_sql, batch)
                total += len(batch)
        print(f"{table:<35} {total:>9,} linhas")

    for name, table, column in INDEXES:
        cur.execute(f'CREATE INDEX IF NOT EXISTS "{name}" ON "{table}" ("{column}")')
    conn.commit()

    print(f"\n{len(INDEXES)} índices criados")
    print("Banco pronto em:", db_path)
    conn.close()


if __name__ == "__main__":
    main()
