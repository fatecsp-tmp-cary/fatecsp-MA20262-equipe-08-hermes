// Pedidos
Auditar(LerPedidos(), {"id_pedido"}, each Preenchido([id_pedido]) and Preenchido([id_cliente]) and Preenchido([status_pedido]) and [data_compra] <> null)
