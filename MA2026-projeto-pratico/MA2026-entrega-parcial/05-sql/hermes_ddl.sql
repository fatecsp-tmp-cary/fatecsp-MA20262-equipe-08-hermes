CREATE TABLE cliente (
    id_cliente TEXT PRIMARY KEY NOT NULL,
    cep TEXT,
    cidade TEXT,
    uf TEXT CHECK (uf IS NULL OR length(uf) = 2)
) STRICT;

CREATE TABLE pedido (
    id_pedido TEXT PRIMARY KEY NOT NULL,
    id_cliente TEXT NOT NULL REFERENCES cliente,
    status_pedido TEXT NOT NULL CHECK (length(status_pedido) > 0),
    data_compra TEXT NOT NULL CHECK (date(data_compra) IS data_compra),
    data_aprovacao TEXT CHECK (data_aprovacao IS NULL OR date(data_aprovacao) IS data_aprovacao)
) STRICT;

CREATE TABLE produto (
    id_produto TEXT PRIMARY KEY NOT NULL,
    categoria TEXT NOT NULL
) STRICT;

CREATE TABLE item_pedido (
    id_pedido TEXT NOT NULL REFERENCES pedido,
    id_item INTEGER NOT NULL CHECK (id_item > 0),
    id_produto TEXT NOT NULL REFERENCES produto,
    id_vendedor TEXT,
    valor_centavos INTEGER NOT NULL CHECK (valor_centavos >= 0),
    frete_centavos INTEGER NOT NULL CHECK (frete_centavos >= 0),
    linha_origem INTEGER NOT NULL UNIQUE CHECK (linha_origem >= 2),
    PRIMARY KEY (id_pedido, id_item)
) STRICT;

CREATE TABLE pagamento (
    id_pedido TEXT NOT NULL REFERENCES pedido,
    id_pagamento INTEGER NOT NULL CHECK (id_pagamento > 0),
    forma_pagamento TEXT NOT NULL CHECK (length(forma_pagamento) > 0),
    parcelas INTEGER CHECK (parcelas IS NULL OR parcelas >= 0),
    valor_pago_centavos INTEGER NOT NULL CHECK (valor_pago_centavos >= 0),
    linha_origem INTEGER NOT NULL UNIQUE CHECK (linha_origem >= 2),
    PRIMARY KEY (id_pedido, id_pagamento)
) STRICT;

CREATE INDEX pedido_cliente ON pedido(id_cliente);
CREATE INDEX pedido_compra ON pedido(data_compra);
CREATE INDEX item_produto ON item_pedido(id_produto);
CREATE INDEX pagamento_forma ON pagamento(forma_pagamento);

CREATE TABLE carga (
    fonte_sha256 TEXT NOT NULL,
    itens INTEGER NOT NULL,
    valor_centavos INTEGER NOT NULL,
    frete_centavos INTEGER NOT NULL,
    pedidos_com_itens INTEGER NOT NULL,
    pagamentos INTEGER NOT NULL,
    valor_pago_centavos INTEGER NOT NULL
) STRICT;
