// Itens
Auditar(LerItens(), {"id_pedido", "id_item"}, each Preenchido([id_pedido]) and Positivo([id_item]) and Preenchido([id_produto]) and NaoNegativo([valor]) and NaoNegativo([frete]))
