// LerPagamentos
() as table =>
    let
        Bruto = LerAba("Lista de pagamentos.xlsx", "Dados brutos"),
        Nomes = Table.RenameColumns(Bruto, {{"order_id", "id_pedido"}, {"payment_sequential", "id_pagamento"}, {"payment_type", "forma_pagamento"}, {"payment_installments", "parcelas"}, {"payment_value", "valor_pago"}}),
        Tipos = Table.TransformColumnTypes(Nomes, {{"id_pedido", type text}, {"id_pagamento", Int64.Type}, {"forma_pagamento", type text}, {"parcelas", Int64.Type}, {"valor_pago", Currency.Type}}, "en-US")
    in
        Tipos
