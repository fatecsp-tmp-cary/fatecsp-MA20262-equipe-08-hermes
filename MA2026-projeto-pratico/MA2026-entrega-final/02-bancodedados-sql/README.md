# Etapa IV · Banco de dados Hermes

O banco [hermes.db](hermes.db) foi gerado a partir dos valores já salvos em `Versao1_PowerQuery.xlsx`.
## Executar

Na pasta desta etapa, com Python 3.11+ e SQLite 3.37+:

```sh
python -m pip install -r requirements.txt
python carregar.py
sqlite3 -header hermes.db < 04_conferencia.sql
sqlite3 -header hermes.db < 03_consultas.sql
```

`carregar.py --fonte CAMINHO --saida CAMINHO` permite validar outro arquivo sem substituir o banco entregue. A carga cria um banco temporário, valida integridade e reconciliação e troca o arquivo de saída após sucesso. Execute com o arquivo de saída fechado no Power BI e em outros leitores.

## Modelo relacional

| Relação | Chave |
|---|---|
| Cliente 1:N pedido | `id_cliente` |
| Pedido 1:0..1 pagamento registrado | `id_pedido` |
| Pedido 1:N registros de venda | `id_pedido` |
| Produto 1:N registros de venda | `id_produto` |

A chave da venda consolidada é `(id_pedido, id_produto)`, pois o cache perdeu a sequência dos itens. O número da linha no XLSX preserva a trilha de auditoria. Os valores são armazenados em centavos inteiros. O carregador confronta os campos da tabela fato com os cadastros da mesma planilha e interrompe a carga se houver divergências de integridade. Produtos presentes na fato e ausentes do cadastro são incorporados com a categoria disponível ou `Sem categoria`.

[01_esquema.sql](01_esquema.sql) define o DDL. [02_views.sql](02_views.sql) publica fato, dimensões e resumo por UF e categoria. [03_consultas.sql](03_consultas.sql) responde às perguntas do painel. [04_conferencia.sql](04_conferencia.sql) compara o banco com a origem e identifica registros sem data.

## Resultado da carga

- 102.424 registros consolidados, 98.665 pedidos com vendas e R$ 12.743.879,01 em valor de vendas.
- Zero diferença em contagem, pedidos e centavos ante o XLSX. `integrity_check` retornou `ok` e `foreign_key_check` retornou zero linhas.
- As quatro views do modelo foram lidas pelo driver SQLite3 ODBC.
- No teste de linhagem, acrescentei R$ 1,00 a um registro em uma cópia temporária da planilha. A view de vendas passou a R$ 12.743.880,01, com a mesma contagem. O banco entregue usa a planilha original.
- Há 14 registros sem data de aprovação. Eles contam nos totais sem filtro de data. A série mensal abrange os registros com data conhecida.
- A origem Olist tinha 112.650 itens. A diferença de 10.226 linhas foi herdada da base escolhida. O meio de pagamento tem somente um valor por pedido e a planilha não fornece valores pagos.

O SHA-256 da planilha é registrado na tabela `carga`. O [projeto Power BI](../04-powerbi-dashboard/README.md) usa as views deste banco.
