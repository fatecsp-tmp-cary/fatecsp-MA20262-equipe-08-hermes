let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT data_compra, ano, ano_mes FROM pbi_calendario"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"data_compra", type date}, {"ano", Int64.Type}, {"ano_mes", type text}}, "en-US")
in
    Tipos
