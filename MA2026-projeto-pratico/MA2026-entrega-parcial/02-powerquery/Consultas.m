section Section1;

// Intervalo nomeado ConfiguracaoHermes (Configuracao!B2).
shared pPastaDados =
    let
        Pasta = Text.Trim(Excel.CurrentWorkbook(){[Name = "ConfiguracaoHermes"]}[Content]{0}[Column1])
    in
        if Pasta = "" then error "Informe a pasta dos arquivos de origem em ConfiguracaoHermes."
        else Text.TrimEnd(Pasta, {"\", "/"}) & "\";

LerAba = (arquivo as text, aba as text) as table =>
    let
        ExcelOrigem = Excel.Workbook(File.Contents(pPastaDados & arquivo), null, true),
        Cabecalhos = Table.PromoteHeaders(ExcelOrigem{[Item = aba, Kind = "Sheet"]}[Data]),
        Linhas = Table.AddIndexColumn(Cabecalhos, "linha_origem", 2, 1, Int64.Type)
    in
        Linhas;

LerClientes = () as table =>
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
        Limpo;

LerProdutos = () as table =>
    let
        Bruto = LerAba("Lista de categorias.xlsx", "Dados brutos"),
        Colunas = Table.SelectColumns(Bruto, {"product_id", "product_category_name", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"product_id", "id_produto"}, {"product_category_name", "categoria"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_produto", type text}, {"categoria", type text}}),
        Categorias = Table.TransformColumns(Tipos, {{"categoria", each
            if _ = null or Text.Trim(_) = "" then "Sem categoria"
            else Text.Lower(Text.Replace(Text.Trim(Text.Clean(_)), "_", " "), "pt-BR"), type text}})
    in
        Categorias;

LerPedidos = () as table =>
    let
        Bruto = LerAba("Lista de pedidos.xlsx", "olist_orders_dataset"),
        Colunas = Table.SelectColumns(Bruto, {"order_id", "customer_id", "order_status", "order_purchase_timestamp", "order_approved_at", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"order_id", "id_pedido"}, {"customer_id", "id_cliente"}, {"order_status", "status_pedido"}, {"order_purchase_timestamp", "data_compra"}, {"order_approved_at", "data_aprovacao"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_pedido", type text}, {"id_cliente", type text}, {"status_pedido", type text}, {"data_compra", type date}, {"data_aprovacao", type date}}, "en-US")
    in
        Tipos;

LerItens = () as table =>
    let
        Bruto = LerAba("Lista de vendas.xlsx", "Bruto"),
        Colunas = Table.SelectColumns(Bruto, {"order_id", "order_item_id", "product_id", "seller_id", "price", "freight_value", "linha_origem"}),
        Nomes = Table.RenameColumns(Colunas, {{"order_id", "id_pedido"}, {"order_item_id", "id_item"}, {"product_id", "id_produto"}, {"seller_id", "id_vendedor"}, {"price", "valor"}, {"freight_value", "frete"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_pedido", type text}, {"id_item", Int64.Type}, {"id_produto", type text}, {"id_vendedor", type text}, {"valor", Currency.Type}, {"frete", Currency.Type}}, "en-US")
    in
        Tipos;

LerPagamentos = () as table =>
    let
        Bruto = LerAba("Lista de pagamentos.xlsx", "Dados brutos"),
        Nomes = Table.RenameColumns(Bruto, {{"order_id", "id_pedido"}, {"payment_sequential", "id_pagamento"}, {"payment_type", "forma_pagamento"}, {"payment_installments", "parcelas"}, {"payment_value", "valor_pago"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_pedido", type text}, {"id_pagamento", Int64.Type}, {"forma_pagamento", type text}, {"parcelas", Int64.Type}, {"valor_pago", Currency.Type}}, "en-US")
    in
        Tipos;

Preenchido = (valor as nullable text) as logical => valor <> null and Text.Trim(valor) <> "";
Positivo = (valor as nullable number) as logical => valor <> null and valor > 0;
NaoNegativo = (valor as nullable number) as logical => valor <> null and valor >= 0;

Auditar = (fonte as table, chaves as list, linhaValida as function) as record =>
    let
        ComSituacao = Table.AddColumn(fonte, "motivo", each
            let Resultado = try linhaValida(_)
            in if Resultado[HasError] then "Erro de conversão" else if Resultado[Value] then null else "Campo obrigatório ou valor inválido", type nullable text),
        Validado = Table.SelectRows(ComSituacao, each [motivo] = null),
        Contagem = Table.Group(Validado, chaves, {{"ocorrencias", each Table.RowCount(_), Int64.Type}}),
        Duplicadas = Table.SelectRows(Contagem, each [ocorrencias] > 1),
        Unicas = Table.NestedJoin(Validado, chaves, Duplicadas, chaves, "Duplicata", JoinKind.LeftAnti),
        ComDuplicata = Table.NestedJoin(Validado, chaves, Duplicadas, chaves, "Duplicata", JoinKind.Inner),
        Diagnostico = Table.SelectColumns(ComSituacao, {"linha_origem", "motivo"}),
        Invalidas = Table.SelectRows(Diagnostico, each [motivo] <> null),
        LinhasDuplicadas = Table.AddColumn(Table.SelectColumns(ComDuplicata, {"linha_origem"}), "motivo", each "Chave repetida", type text)
    in
        [Dados = Table.RemoveColumns(Unicas, {"motivo", "Duplicata"}), Rejeitados = Table.Combine({Invalidas, LinhasDuplicadas})];

Clientes = Auditar(LerClientes(), {"id_cliente"}, each Preenchido([id_cliente]));
Produtos = Auditar(LerProdutos(), {"id_produto"}, each Preenchido([id_produto]));
Pedidos = Auditar(LerPedidos(), {"id_pedido"}, each Preenchido([id_pedido]) and Preenchido([id_cliente]) and Preenchido([status_pedido]) and [data_compra] <> null);
Itens = Auditar(LerItens(), {"id_pedido", "id_item"}, each Preenchido([id_pedido]) and Positivo([id_item]) and Preenchido([id_produto]) and NaoNegativo([valor]) and NaoNegativo([frete]));
Pagamentos = Auditar(LerPagamentos(), {"id_pedido", "id_pagamento"}, each Preenchido([id_pedido]) and Positivo([id_pagamento]) and Preenchido([forma_pagamento]) and NaoNegativo([valor_pago]));

shared D_clientes = Clientes[Dados];
shared D_categorias = Produtos[Dados];
shared D_pedidos = Pedidos[Dados];
shared F_vendas = Itens[Dados];
shared D_pagamentos = Pagamentos[Dados];
shared F_pagamentos = D_pagamentos;

shared Rejeitados =
    let
        Origens = {{"Lista de clientes.xlsx", Clientes}, {"Lista de categorias.xlsx", Produtos}, {"Lista de pedidos.xlsx", Pedidos}, {"Lista de vendas.xlsx", Itens}, {"Lista de pagamentos.xlsx", Pagamentos}},
        Tabelas = List.Transform(Origens, (origem) => Table.AddColumn(origem{1}[Rejeitados], "arquivo", each origem{0}, type text))
    in
        Table.ReorderColumns(Table.Combine(Tabelas), {"arquivo", "linha_origem", "motivo"});

shared Conferencia =
    let
        Bases = {{"Clientes", Clientes, null}, {"Produtos", Produtos, null}, {"Pedidos", Pedidos, null}, {"Itens", Itens, "valor"}, {"Pagamentos", Pagamentos, "valor_pago"}},
        Linhas = List.Transform(Bases, (base) =>
            let
                Aceitos = Table.RowCount(base{1}[Dados]),
                Rejeicoes = Table.RowCount(base{1}[Rejeitados]),
                Total = if base{2} = null then null else List.Sum(Table.Column(base{1}[Dados], base{2}), Precision.Decimal)
            in
                {base{0}, Aceitos + Rejeicoes, Aceitos, Rejeicoes, Total}),
        Tabela = #table({"base", "linhas_origem", "linhas_validas", "linhas_rejeitadas", "valor_valido"}, Linhas),
        Resultado = Table.TransformColumnTypes(Tabela, {{"base", type text}, {"linhas_origem", Int64.Type}, {"linhas_validas", Int64.Type}, {"linhas_rejeitadas", Int64.Type}, {"valor_valido", Currency.Type}})
    in
        Resultado;
