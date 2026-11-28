let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT id_pedido, id_produto, valor_centavos, id_item, frete_centavos FROM pbi_vendas"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"id_pedido", type text}, {"id_produto", type text}, {"valor_centavos", Int64.Type}, {"id_item", Int64.Type}, {"frete_centavos", Int64.Type}}, "en-US")
in
    Tipos
