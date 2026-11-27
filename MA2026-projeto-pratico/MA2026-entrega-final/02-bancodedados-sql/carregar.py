"""Carrega as tabelas da Etapa II ou reconcilia diretamente os XLSX de origem."""
import argparse
from contextlib import ExitStack
from datetime import date, datetime
from decimal import Decimal
from hashlib import file_digest, sha256
import os
from pathlib import Path
import sqlite3
from tempfile import mkstemp

from openpyxl import load_workbook

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parents[1] / "MA2026-entrega-parcial" / "02-powerquery" / "Hermes_02_PowerQuery.xlsx"

TABELAS = (
    ("cliente", "D_clientes", "id_cliente cep cidade uf", "Lista de clientes.xlsx",
     "olist_customers_dataset", "customer_id customer_zip_code_prefix customer_city customer_state"),
    ("pedido", "D_pedidos", "id_pedido id_cliente status_pedido data_compra data_aprovacao",
     "Lista de pedidos.xlsx", "olist_orders_dataset",
     "order_id customer_id order_status order_purchase_timestamp order_approved_at"),
    ("produto", "D_categorias", "id_produto categoria", "Lista de categorias.xlsx", "Dados brutos",
     "product_id product_category_name"),
    ("item_pedido", "F_vendas", "id_pedido id_item id_produto id_vendedor valor frete",
     "Lista de vendas.xlsx", "Bruto",
     "order_id order_item_id product_id seller_id price freight_value"),
    ("pagamento", "F_pagamentos", "id_pedido id_pagamento forma_pagamento parcelas valor_pago",
     "Lista de pagamentos.xlsx", "Dados brutos",
     "order_id payment_sequential payment_type payment_installments payment_value"),
)


def sheet(book, title, fields, source_line):
    if title in ("F_vendas", "Bruto") and title not in book.sheetnames:
        title = "olist_order_items_dataset"
    if title == "F_pagamentos" and title not in book.sheetnames:
        title = "D_pagamentos"
    if title not in book.sheetnames:
        raise ValueError(f"Aba {title!r} ausente. Atualize o arquivo com Consultas.m.")
    lines = iter(book[title].values)
    header = next(lines)
    missing = set(fields.split()) - set(header)
    if source_line and "linha_origem" not in header:
        missing.add("linha_origem")
    if missing:
        raise ValueError(f"{title}: colunas ausentes {sorted(missing)}. Atualize o arquivo com Consultas.m.")
    positions = [header.index(field) for field in fields.split()]
    line_position = header.index("linha_origem") if source_line else None
    for line, row in enumerate(lines, 2):
        if any(value is not None for value in row):
            yield (row[line_position] if source_line else line), tuple(row[index] for index in positions)


def date_key(value):
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date().isoformat()
    if isinstance(value, date):
        return value.isoformat()
    raise ValueError(f"Data inválida: {value!r}")


def cents(value):
    if not isinstance(value, (Decimal, int, float, str)):
        raise ValueError(f"Valor monetário inválido: {value!r}")
    amount = Decimal(str(value)) * 100
    if not amount.is_finite() or amount < 0 or amount != amount.to_integral_value():
        raise ValueError(f"Valor inválido para centavos: {value!r}")
    return int(amount)


def cliente(line, key, cep, city, uf):
    return (key, str(cep).strip().zfill(5) if cep is not None else None,
            city.strip().lower() if city else None, uf.strip().upper() if uf else None)


def pedido(line, key, customer, status, purchase, approved):
    return key, customer, status, date_key(purchase), date_key(approved)


def produto(line, key, category):
    label = category.strip().replace("_", " ").lower() if category else ""
    return key, "Sem categoria" if label in ("", "sem categoria") else label


def item_pedido(line, order, item, product, seller, price, freight):
    return order, item, product, seller, cents(price), cents(freight), line


def pagamento(line, order, sequence, method, installments, amount):
    return order, sequence, method, installments, cents(amount), line


def load(db, source, raw):
    with ExitStack() as opened, db:
        if not raw:
            workbook = load_workbook(source, read_only=True, data_only=True)
            opened.callback(workbook.close)
            if "Rejeitados" in workbook.sheetnames:
                rejected = workbook["Rejeitados"].iter_rows(min_row=2, values_only=True)
                if any(any(cell is not None for cell in row) for row in rejected):
                    raise ValueError("A Etapa II registra rejeições. Revise a aba Rejeitados antes da carga.")

        checksums = []
        tables = {}
        for transform, spec in zip((cliente, pedido, produto, item_pedido, pagamento), TABELAS):
            name, title, fields, raw_file, raw_sheet, raw_fields = spec
            path = source / raw_file if raw else source
            if raw:
                workbook = load_workbook(path, read_only=True, data_only=True)
                opened.callback(workbook.close)
            if raw or not checksums:
                with path.open("rb") as stream:
                    checksums.append(file_digest(stream, "sha256").hexdigest())
            source_line = not raw and name in ("item_pedido", "pagamento")
            values = sheet(workbook, raw_sheet if raw else title, raw_fields if raw else fields, source_line)
            records = [transform(line, *row) for line, row in values]
            if not records:
                raise ValueError(f"{name}: tabela sem registros")
            placeholders = ", ".join("?" for _ in records[0])
            db.executemany(f"INSERT INTO {name} VALUES ({placeholders})", records)
            if source_line or raw and name in ("item_pedido", "pagamento"):
                tables[name] = records

        items, payments = tables["item_pedido"], tables["pagamento"]
        expected = (len(items), sum(row[4] for row in items), sum(row[5] for row in items),
                    len({row[0] for row in items}), len(payments), sum(row[4] for row in payments))
        digest = sha256("".join(checksums).encode()).hexdigest() if raw else checksums[0]
        db.execute("INSERT INTO carga VALUES (?, ?, ?, ?, ?, ?, ?)", (digest, *expected))
        sales = db.execute("""
            SELECT count(*), sum(valor_centavos), sum(frete_centavos), count(DISTINCT id_pedido)
            FROM pbi_vendas JOIN pbi_pedidos USING (id_pedido) JOIN pbi_produtos USING (id_produto)
        """).fetchone()
        paid = db.execute("""
            SELECT count(*), sum(valor_pago_centavos)
            FROM pbi_pagamentos JOIN pbi_pedidos USING (id_pedido)
        """).fetchone()
        if (sales + paid != expected or db.execute("PRAGMA foreign_key_check").fetchone()
                or db.execute("PRAGMA integrity_check").fetchone() != ("ok",)):
            raise ValueError(f"Banco não reconciliado. Esperado: {expected}. Carregado: {sales + paid}.")
    return expected


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sources = parser.add_mutually_exclusive_group()
    sources.add_argument("--fonte", type=Path, default=SOURCE, help="XLSX atualizado no Power Query")
    sources.add_argument("--dados", type=Path, help="Pasta das cinco planilhas brutas, para conferência independente")
    parser.add_argument("--saida", type=Path, default=HERE / "hermes.db")
    args = parser.parse_args()
    source = args.dados or args.fonte
    if source.resolve() == args.saida.resolve():
        parser.error("A fonte e a saída devem ser arquivos diferentes")
    descriptor, filename = mkstemp(prefix=".hermes-", suffix=".db", dir=args.saida.resolve().parent)
    os.close(descriptor)
    staged = Path(filename)
    try:
        db = sqlite3.connect(staged)
        try:
            db.execute("PRAGMA foreign_keys = ON")
            for script in ("01_esquema.sql", "02_views.sql"):
                db.executescript((HERE / script).read_text(encoding="utf-8-sig"))
            result = load(db, source, raw=args.dados is not None)
        finally:
            db.close()
        staged.replace(args.saida)
    finally:
        staged.unlink(missing_ok=True)
    print(f"Itens: {result[0]} | Pedidos: {result[3]} | Produtos em centavos: {result[1]}")
    print(f"Pagamentos: {result[4]} | Valor pago em centavos: {result[5]}")


if __name__ == "__main__":
    main()
