let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT id_produto, categoria FROM pbi_produtos"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"id_produto", type text}, {"categoria", type text}}, "en-US")
in
    Tipos
