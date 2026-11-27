let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT id_pedido, data_compra, regiao, uf, cidade, cidade_uf, status_pedido FROM pbi_pedidos"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"id_pedido", type text}, {"data_compra", type date}, {"regiao", type text}, {"uf", type text}, {"cidade", type text}, {"cidade_uf", type text}, {"status_pedido", type text}}, "en-US")
in
    Tipos
