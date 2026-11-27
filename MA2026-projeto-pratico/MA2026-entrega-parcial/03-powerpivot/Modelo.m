section Section1;

// Informe o caminho absoluto do XLSX salvo na Etapa II.
shared pArquivoEtapa2 = "C:\dados\Hermes_02_PowerQuery.xlsx" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true];

Etapa2 = Excel.Workbook(File.Contents(pArquivoEtapa2), null, true);
LerTabela = (nome as text, tipos as list) as table =>
    let
        Dados = Etapa2{[Item=nome, Kind="Table"]}[Data],
        Colunas = Table.SelectColumns(Dados, List.Transform(tipos, each _{0}))
    in
        Table.TransformColumnTypes(Colunas, tipos, "en-US");

shared D_clientes = LerTabela("D_clientes", {{"id_cliente", type text}, {"cep", type text},
    {"cidade", type text}, {"uf", type text}});

shared D_categorias = LerTabela("D_categorias", {{"id_produto", type text}, {"categoria", type text}});

shared D_pedidos = LerTabela("D_pedidos", {{"id_pedido", type text}, {"id_cliente", type text},
    {"status_pedido", type text}, {"data_compra", type date}});

shared F_vendas = LerTabela("F_vendas", {{"id_pedido", type text}, {"id_item", Int64.Type},
    {"id_produto", type text}, {"valor", Currency.Type}, {"frete", Currency.Type}});

shared D_pagamentos = LerTabela("D_pagamentos", {{"id_pedido", type text}, {"id_pagamento", Int64.Type},
    {"forma_pagamento", type text}, {"parcelas", Int64.Type}, {"valor_pago", Currency.Type}});

shared Calendario =
    let
        Compras = List.Buffer(D_pedidos[data_compra]),
        Inicio = List.Min(Compras),
        Fim = List.Max(Compras),
        Dias = List.Dates(Inicio, Duration.Days(Fim - Inicio) + 1, #duration(1, 0, 0, 0)),
        Datas = Table.FromColumns({Dias}, type table [data_compra = date]),
        Ano = Table.AddColumn(Datas, "ano", each Date.Year([data_compra]), Int64.Type),
        Mes = Table.AddColumn(Ano, "ano_mes", each Date.ToText([data_compra], "yyyy-MM", "en-US"), type text)
    in
        Mes;
