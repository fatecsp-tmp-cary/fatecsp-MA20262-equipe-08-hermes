// Conferencia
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
        Resultado
