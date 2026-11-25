CREATE TABLE cliente (
    id_cliente TEXT PRIMARY KEY NOT NULL,
    cep TEXT,
    cidade TEXT,
    uf TEXT CHECK (uf IS NULL OR length(uf) = 2)
) STRICT;

CREATE TABLE pedido (
    id_pedido TEXT PRIMARY KEY NOT NULL,
    id_cliente TEXT NOT NULL REFERENCES cliente,
    data_aprovacao TEXT CHECK (data_aprovacao IS NULL OR date(data_aprovacao) IS data_aprovacao)
) STRICT;

CREATE TABLE pagamento_registrado (
    id_pedido TEXT PRIMARY KEY NOT NULL REFERENCES pedido,
    forma TEXT NOT NULL CHECK (length(trim(forma)) > 0)
) STRICT;

CREATE TABLE produto (
    id_produto TEXT PRIMARY KEY NOT NULL,
    categoria TEXT NOT NULL
) STRICT;

-- A fonte perdeu a sequência original. A chave abaixo identifica o registro consolidado.
CREATE TABLE venda_consolidada (
    id_pedido TEXT NOT NULL REFERENCES pedido,
    id_produto TEXT NOT NULL REFERENCES produto,
    valor_centavos INTEGER NOT NULL CHECK (valor_centavos >= 0),
    linha_xlsx INTEGER NOT NULL UNIQUE CHECK (linha_xlsx >= 2),
    PRIMARY KEY (id_pedido, id_produto)
) STRICT;

CREATE INDEX pedido_cliente ON pedido(id_cliente);
CREATE INDEX pedido_aprovacao ON pedido(data_aprovacao);
CREATE INDEX venda_produto ON venda_consolidada(id_produto);

CREATE TABLE carga (
    fonte_sha256 TEXT NOT NULL,
    linhas_vendas INTEGER NOT NULL,
    valor_centavos INTEGER NOT NULL,
    pedidos_vendas INTEGER NOT NULL
) STRICT;
