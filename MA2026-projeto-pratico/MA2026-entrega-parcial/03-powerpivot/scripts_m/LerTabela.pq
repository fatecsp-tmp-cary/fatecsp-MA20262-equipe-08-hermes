// LerTabela
(nome as text, tipos as list) as table =>
    let
        Dados = Etapa2{[Item=nome, Kind="Table"]}[Data],
        Colunas = Table.SelectColumns(Dados, List.Transform(tipos, each _{0}))
    in
        Table.TransformColumnTypes(Colunas, tipos, "en-US")
