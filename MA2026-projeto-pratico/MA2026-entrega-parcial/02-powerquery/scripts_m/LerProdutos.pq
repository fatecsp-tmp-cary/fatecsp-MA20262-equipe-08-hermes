// LerProdutos
() as table =>
    let
        Bruto = LerAba("Lista de categorias.xlsx", "Dados brutos"),
        Colunas = Table.SelectColumns(Bruto, {"product_id", "product_category_name", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"product_id", "id_produto"}, {"product_category_name", "categoria"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_produto", type text}, {"categoria", type text}}),
        Categorias = Table.TransformColumns(Tipos, {{"categoria", each
            if _ = null or Text.Trim(_) = "" then "Sem categoria"
            else Text.Lower(Text.Replace(Text.Trim(Text.Clean(_)), "_", " "), "pt-BR"), type text}})
    in
        Categorias
