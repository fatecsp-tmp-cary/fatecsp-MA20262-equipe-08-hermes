let
    Fonte = Odbc.Query(pConexaoODBC, "SELECT id_pedido, id_pagamento, forma_pagamento, valor_pago_centavos FROM pbi_pagamentos"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"id_pedido", type text}, {"id_pagamento", Int64.Type}, {"forma_pagamento", type text}, {"valor_pago_centavos", Int64.Type}}, "en-US")
in
    Tipos
