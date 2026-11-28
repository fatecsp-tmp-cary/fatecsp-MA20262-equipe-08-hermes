// LerClientes
() as table =>
    let
        Bruto = LerAba("Lista de clientes.xlsx", "olist_customers_dataset"),
        Colunas = Table.SelectColumns(Bruto, {"customer_id", "customer_zip_code_prefix", "customer_city", "customer_state", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"customer_id", "id_cliente"}, {"customer_zip_code_prefix", "cep"}, {"customer_city", "cidade"}, {"customer_state", "uf"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_cliente", type text}, {"cep", type text}, {"cidade", type text}, {"uf", type text}}),
        Limpo = Table.TransformColumns(Tipos, {
            {"cep", each if _ = null then null else Text.PadStart(Text.Trim(_), 5, "0"), type text},
            {"cidade", each if _ = null then null else Text.Lower(Text.Trim(Text.Clean(_)), "pt-BR"), type text},
            {"uf", each if _ = null then null else Text.Upper(Text.Trim(_)), type text}
        })
    in
        Limpo
