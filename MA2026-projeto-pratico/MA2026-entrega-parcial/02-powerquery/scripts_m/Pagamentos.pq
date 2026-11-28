// Pagamentos
Auditar(LerPagamentos(), {"id_pedido", "id_pagamento"}, each Preenchido([id_pedido]) and Positivo([id_pagamento]) and Preenchido([forma_pagamento]) and NaoNegativo([valor_pago]))
