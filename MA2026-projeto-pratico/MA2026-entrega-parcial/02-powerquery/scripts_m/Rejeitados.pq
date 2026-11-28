// Rejeitados
let
        Origens = {{"Lista de clientes.xlsx", Clientes}, {"Lista de categorias.xlsx", Produtos}, {"Lista de pedidos.xlsx", Pedidos}, {"Lista de vendas.xlsx", Itens}, {"Lista de pagamentos.xlsx", Pagamentos}},
        Tabelas = List.Transform(Origens, (origem) => Table.AddColumn(origem{1}[Rejeitados], "arquivo", each origem{0}, type text))
    in
        Table.ReorderColumns(Table.Combine(Tabelas), {"arquivo", "linha_origem", "motivo"})
