// LerItens
() as table =>
    let
        Bruto = LerAba("Lista de vendas.xlsx", "Bruto"),
        Colunas = Table.SelectColumns(Bruto, {"order_id", "order_item_id", "product_id", "seller_id", "price", "freight_value", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"order_id", "id_pedido"}, {"order_item_id", "id_item"}, {"product_id", "id_produto"}, {"seller_id", "id_vendedor"}, {"price", "valor"}, {"freight_value", "frete"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_pedido", type text}, {"id_item", Int64.Type}, {"id_produto", type text}, {"id_vendedor", type text}, {"valor", Currency.Type}, {"frete", Currency.Type}}, "en-US")
    in
        Tipos
