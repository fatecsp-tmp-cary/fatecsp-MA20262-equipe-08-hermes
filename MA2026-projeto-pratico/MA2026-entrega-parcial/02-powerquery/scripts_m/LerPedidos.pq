// LerPedidos
() as table =>
    let
        Bruto = LerAba("Lista de pedidos.xlsx", "olist_orders_dataset"),
        Colunas = Table.SelectColumns(Bruto, {"order_id", "customer_id", "order_status", "order_purchase_timestamp", "order_approved_at", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"order_id", "id_pedido"}, {"customer_id", "id_cliente"}, {"order_status", "status_pedido"}, {"order_purchase_timestamp", "data_compra"}, {"order_approved_at", "data_aprovacao"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_pedido", type text}, {"id_cliente", type text}, {"status_pedido", type text}, {"data_compra", type date}, {"data_aprovacao", type date}}, "en-US")
    in
        Tipos
