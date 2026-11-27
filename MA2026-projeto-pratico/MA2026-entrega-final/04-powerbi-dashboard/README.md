# Etapa V · Painel Hermes

Abra a entrega [Hermes_Dashboard.pbix](Hermes_Dashboard.pbix) no Power BI Desktop ou consulte a [exportação das quatro páginas visíveis](Hermes_Dashboard.pdf). O [projeto editável](Hermes.pbip), as [consultas M](m/) e o [modelo documentado](docs/modelo_powerbi.md) permitem reproduzir o painel. O projeto lê apenas as views do [SQLite da Etapa IV](../../MA2026-entrega-parcial/05-sql/README.md).

1. No PowerShell de 64 bits, execute `./Testar-ConexaoSQLite.ps1` na pasta do painel. O script verifica as cinco views e imprime a conexão direta em modo somente leitura. Em outro computador, use **Transformar dados > Editar parâmetros** e cole a última linha da saída em `pConexaoODBC`. Se o Desktop pedir o modo de autenticação, selecione **Padrão ou Personalizada** e deixe o campo em branco. A conexão depende do driver SQLite3 ODBC de 64 bits.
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

A atualização no Power BI Desktop carregou as cinco views por conexão direta. O PBIX salvo tem cinco páginas e 18 segmentações em seis grupos sincronizados. O PDF nativo contém as quatro páginas visíveis. A página **Conferência** permanece oculta no PBIX e os resultados tabulares completos estão nos CSVs abaixo. O tema visual é o tema padrão do relatório. No PDF, o cartão da visão geral abrevia o valor em produtos. O total completo aparece na tabela da página de cidades e categorias.

[Guia individual da Etapa V, pp. 11–20, 41–44, 52–56 e 68](../../MA2026-entrega-parcial/04-documentacao/guias/FatecSP_MA_Guia_Etapa5_PowerBI_CafeData.pdf#page=11)

## Batimento com SQL

Os blocos de `validacao.dax` foram executados no modelo carregado pelo Power BI Desktop. Em cada recorte, todas as chaves e todos os valores coincidiram com o SQLite. A comparação independe da ordem das linhas.

| Recorte | Resultado DAX | Evidência SQL | Grupos coincidentes |
| --- | --- | --- | ---: |
| Região e UF | [dax_q1.csv](evidencias/dax_q1.csv) | [Q1](../../MA2026-entrega-parcial/05-sql/evidencias/q1.csv) | 27 |
| UF e categoria | [dax_q3.csv](evidencias/dax_q3.csv) | [Q3](../../MA2026-entrega-parcial/05-sql/evidencias/q3.csv) | 1394 |
| Meio de pagamento | [dax_q4.csv](evidencias/dax_q4.csv) | [Q4](../../MA2026-entrega-parcial/05-sql/evidencias/q4.csv) | 5 |
| Status do pedido | [dax_q5.csv](evidencias/dax_q5.csv) | [Q5](../../MA2026-entrega-parcial/05-sql/evidencias/q5.csv) | 7 |
