"""Carrega o cache publicado do Power Query sem atualizar o Excel."""
import argparse
from datetime import date, datetime
from decimal import Decimal
from hashlib import file_digest
from pathlib import Path
import sqlite3
from tempfile import TemporaryDirectory

from openpyxl import load_workbook

HERE = Path(__file__).resolve().parent
SOURCE = (HERE.parents[1] / "MA2026-entrega-parcial" / "02-powerquery" /
          "Versao1_PowerQuery.xlsx")
UNKNOWN = "Sem categoria"


def sheet(book, title, fields):
    lines = book[title].values
    header = next(lines)
    positions = [header.index(field) for field in fields.split()]
    for line, row in enumerate(lines, 2):
        if any(value is not None for value in row):
            yield line, tuple(row[index] for index in positions)


def dim(book, sheet_name, fields, transform):
    result = {}
    for row_number, (key, *values) in sheet(book, sheet_name, fields):
        if not key or key in result:
            raise ValueError(f"{sheet_name}:{row_number}: chave ausente ou repetida: {key!r}")
        result[key] = transform(*values)
    return result


def date_key(value):
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date().isoformat()
    if isinstance(value, date):
        return value.isoformat()
    raise ValueError(f"Data de aprovação inválida: {value!r}")


def category(value):
    return UNKNOWN if not value or not str(value).strip(" -") else value


def cents(value):
    if not isinstance(value, (Decimal, int, float)):
        raise ValueError(f"Valor não numérico no cache: {value!r}")
    number = Decimal(str(value)) * 100
    if not number.is_finite() or number < 0 or number != number.to_integral_value():
        raise ValueError(f"Valor inválido para centavos: {value!r}")
    return int(number)


def load(db, workbook, sha):
    clients = dim(workbook, "D_clientes", "id_cliente cep cidade_cliente estado_cliente",
                  lambda cep, city, uf: (str(cep) if cep is not None else None, city, uf))
    orders = dim(workbook, "D_pedidos", "id_pedido id_cliente data_pedido_aprovado",
                 lambda customer, approved: (customer, date_key(approved)))
    payments = dim(workbook, "D_pagamentos", "id_pedido forma_pagamento", lambda form: form)
    products = dim(workbook, "D_categorias", "id_produto categoria", category)

    fields = ("id_cliente id_pedido id_produto categoria valor forma_pagamento "
              "data_pedido_aprovado cep cidade_cliente estado_cliente")
    sales = []
    for line, row in sheet(workbook, "olist_order_items_dataset", fields):
        customer, order, product, group, value, payment, approved, cep, city, uf = row
        if (orders.get(order) != (customer, date_key(approved)) or
                clients.get(customer) != (str(cep) if cep is not None else None, city, uf) or
                payments.get(order) != payment):
            raise ValueError(f"Linha {line}: cache da fato diverge de pedidos, clientes ou pagamentos")
        group = category(group)
        if products.setdefault(product, group) != group:
            raise ValueError(f"Linha {line}: categoria da fato diverge do cadastro")
        sales.append((order, product, cents(value), line))
    if not sales:
        raise ValueError("O cache da fato não contém registros")

    with db:
        db.executemany("INSERT INTO cliente VALUES (?, ?, ?, ?)",
                       ((key, *value) for key, value in clients.items()))
        db.executemany("INSERT INTO pedido VALUES (?, ?, ?)",
                       ((key, *value) for key, value in orders.items()))
        db.executemany("INSERT INTO pagamento_registrado VALUES (?, ?)", payments.items())
        db.executemany("INSERT INTO produto VALUES (?, ?)", products.items())
        db.executemany("INSERT INTO venda_consolidada VALUES (?, ?, ?, ?)", sales)
        expected = len(sales), sum(row[2] for row in sales), len({row[0] for row in sales})
        db.execute("INSERT INTO carga VALUES (?, ?, ?, ?)", (sha, *expected))
        actual = db.execute("""
            SELECT count(*), sum(v.valor_centavos), count(DISTINCT v.id_pedido)
            FROM pbi_vendas v JOIN pbi_pedidos USING(id_pedido)
            JOIN pbi_produtos USING(id_produto)
        """).fetchone()
        if (actual != expected or db.execute("PRAGMA foreign_key_check").fetchone()
                or db.execute("PRAGMA integrity_check").fetchone() != ("ok",)):
            raise ValueError(f"Banco não reconciliado. Esperado: {expected}; carregado: {actual}")
    return actual


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fonte", type=Path, default=SOURCE)
    parser.add_argument("--saida", type=Path, default=HERE / "hermes.db")
    args = parser.parse_args()
    if args.fonte.resolve() == args.saida.resolve():
        parser.error("A fonte e a saída devem ser arquivos diferentes")
    with args.fonte.open("rb") as source:
        sha = file_digest(source, "sha256").hexdigest()
    workbook = load_workbook(args.fonte, read_only=True, data_only=True)
    try:
        with TemporaryDirectory(dir=args.saida.resolve().parent) as folder:
            staged = Path(folder) / "hermes.db"
            db = sqlite3.connect(staged)
            try:
                db.execute("PRAGMA foreign_keys = ON")
                for script in ("01_esquema.sql", "02_views.sql"):
                    db.executescript((HERE / script).read_text(encoding="utf-8"))
                result = load(db, workbook, sha)
            finally:
                db.close()
            staged.replace(args.saida)
    finally:
        workbook.close()
    print(f"Registros: {result[0]} | Valor em centavos: {result[1]} | Pedidos: {result[2]}")
    print(f"SHA-256 da fonte: {sha}")


if __name__ == "__main__":
    main()
