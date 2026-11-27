# Etapa V · Painel Hermes

Abra [Hermes.pbip](Hermes.pbip) no Power BI Desktop. O projeto lê apenas as views do [SQLite da Etapa IV](../../MA2026-entrega-parcial/05-sql/README.md).

1. No PowerShell de 64 bits, execute `./Testar-ConexaoSQLite.ps1` na pasta do painel. O script verifica as cinco views e imprime a conexão direta com o banco local. Se o DSN de usuário `HermesSQLite` já aponta para o banco desta cópia, mantenha o parâmetro padrão. Em caso de erro `HY000`, `IM006` ou `IM002`, use **Transformar dados > Editar parâmetros** e cole a última linha da saída em `pConexaoODBC`. A conexão direta usa o driver SQLite3 de 64 bits e abre o banco em modo somente leitura.
2. Abra o projeto e atualize o modelo. Confira as [medidas](dax/medidas_finais.dax) e execute [validacao.dax](validacao.dax) na exibição de consultas DAX.
3. Confira filtros de status, UF e categoria, e use o detalhamento de UF a partir do gráfico da visão geral.
4. Salve em `Hermes_Dashboard.pbix` e exporte as páginas em `Hermes_Dashboard.pdf`.

## Páginas

| Página | Pergunta |
| --- | --- |
| Visão geral | Quais UFs concentram o valor e como ele evolui por mês de compra? |
| Cidades e categorias | Quais cidades e categorias lideram no recorte selecionado? |
| Pagamentos | Quantos pedidos usaram cada meio e quanto foi pago? |
| Detalhe da UF | Como valor e pedidos se distribuem dentro da UF? |
| Conferência (oculta) | Quais valores devem ser comparados com o SQLite? |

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

O PDF de conferência registra os resultados SQL. A conexão direta foi verificada nas cinco views. A carga e as medidas gerais foram executadas no Desktop na revisão anterior. A nova página e os quatro batimentos abaixo aguardam execução nativa. O guia pede o PBIX e a exportação PDF nativa.

Referência de conexão, interação e validação: Guia V, pp. 11–20, 41–44 e 52–56.

## Batimento com SQL

Execute cada bloco de `validacao.dax` e compare as linhas pelas respectivas chaves. A ordem das linhas pode variar.

| Recorte no DAX | Evidência SQL |
| --- | --- |
| Região e UF | [Q1](../../MA2026-entrega-parcial/05-sql/evidencias/q1.csv) |
| UF e categoria | [Q3](../../MA2026-entrega-parcial/05-sql/evidencias/q3.csv) |
| Meio de pagamento | [Q4](../../MA2026-entrega-parcial/05-sql/evidencias/q4.csv) |
| Status do pedido | [Q5](../../MA2026-entrega-parcial/05-sql/evidencias/q5.csv) |
