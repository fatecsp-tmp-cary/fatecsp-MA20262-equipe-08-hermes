# Etapa V · Painel Hermes

Abra [Hermes.pbip](Hermes.pbip) no Power BI Desktop. O projeto lê apenas as views do [SQLite da Etapa IV](../02-bancodedados-sql/README.md).

1. No Administrador ODBC de 64 bits, crie um DSN de usuário `HermesSQLite` com o driver SQLite3 e aponte-o para `02-bancodedados-sql/hermes.db`. Se o DSN tiver outro nome, ajuste `pConexaoODBC` para `dsn=NOME`. O parâmetro aceita também uma conexão direta com `Driver={SQLite3 ODBC Driver};Database=CAMINHO;ReadOnly=1;`.
2. Abra o projeto e atualize o modelo. Confira as [medidas](medidas.dax) e execute [validacao.dax](validacao.dax) na exibição de consultas DAX.
3. Confira filtros de status, UF e categoria, e use o detalhamento de UF a partir do gráfico da visão geral.
4. Salve em `Hermes_Dashboard.pbix` e exporte as páginas em `Hermes_Dashboard.pdf`.

## Páginas

| Página | Pergunta |
| --- | --- |
| Visão geral | Quais UFs concentram o valor e como ele evolui por mês de compra? |
| Cidades e categorias | Quais cidades e categorias lideram no recorte selecionado? |
| Pagamentos | Quantos pedidos usaram cada meio e quanto foi pago? |
| Detalhe da UF | Como valor e pedidos se distribuem dentro da UF? |

A visão geral considera todos os pedidos que têm itens e permite delimitar a análise por status. A página de pagamentos usa lançamentos por pedido e sequência. Um pedido pode ser contado em mais de um meio. Frete e valor pago são medidas distintas do valor em produtos.

## Conferência da base

| Indicador | Referência SQL |
| --- | ---: |
| Valor em produtos | R$ 13.591.643,70 |
| Pedidos com itens | 98.666 |
| Itens | 112.650 |
| Valor médio por pedido | R$ 137,75 |
| Valor em produtos em SP | R$ 5.202.955,05 |
| Valor pago no cartão de crédito | R$ 12.542.084,19 |

O PDF de conferência registra os resultados SQL. A atualização e os visuais do PBIP ainda precisam de teste nativo no Desktop. O guia pede o PBIX e a exportação PDF nativa.

Referência de conexão, interação e validação: Guia V, pp. 11–20, 41–44 e 52–56.
