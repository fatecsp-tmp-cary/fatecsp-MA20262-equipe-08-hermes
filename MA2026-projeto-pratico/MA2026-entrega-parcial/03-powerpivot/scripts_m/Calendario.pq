// Calendario
let
        Compras = List.Buffer(D_pedidos[data_compra]),
        Inicio = List.Min(Compras),
        Fim = List.Max(Compras),
        Dias = List.Dates(Inicio, Duration.Days(Fim - Inicio) + 1, #duration(1, 0, 0, 0)),
        Datas = Table.FromColumns({Dias}, type table [data_compra = date]),
        Ano = Table.AddColumn(Datas, "ano", each Date.Year([data_compra]), Int64.Type),
        Mes = Table.AddColumn(Ano, "ano_mes", each Date.ToText([data_compra], "yyyy-MM", "en-US"), type text)
    in
        Mes
