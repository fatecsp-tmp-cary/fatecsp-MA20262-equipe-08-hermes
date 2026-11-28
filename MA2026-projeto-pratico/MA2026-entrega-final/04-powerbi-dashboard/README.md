# Etapa V · Painel Hermes

Abra a entrega [Hermes_Dashboard.pbix](Hermes_Dashboard.pbix) no Power BI Desktop ou consulte a [exportação das quatro páginas visíveis](Hermes_Dashboard.pdf). As [consultas M](m/) e o [modelo documentado](docs/modelo_powerbi.md) registram a implementação do painel. O projeto lê apenas as views do [SQLite da Etapa IV](../../MA2026-entrega-parcial/05-sql/README.md).

1. Instale o driver SQLite3 ODBC de 64 bits. No PBIX, use **Transformar dados > Editar parâmetros** e ajuste `pConexaoODBC` para `Driver={SQLite3 ODBC Driver};Database=C:\caminho\para\hermes.db;ReadOnly=1;`. Use o caminho absoluto do banco da Etapa IV. Se o Desktop pedir autenticação, selecione **Padrão ou Personalizada** e deixe o campo de credenciais em branco.
2. Abra o PBIX e atualize o modelo. Confira as [medidas](dax/medidas_finais.dax) e execute [validacao.dax](evidencias/validacao.dax) na exibição de consultas DAX.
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

Referência externa: Guia Prático da Etapa V, pp. 11–20, 41–44, 52–56 e 68.

## Batimento com SQL

Os blocos de [validacao.dax](evidencias/validacao.dax) foram executados no modelo carregado pelo Power BI Desktop. Em cada recorte, todas as chaves e todos os valores coincidiram com o SQLite. A comparação independe da ordem das linhas.

| Recorte | Resultado DAX | Evidência SQL | Grupos coincidentes |
| --- | --- | --- | ---: |
| Região e UF | [dax_q1.csv](evidencias/dax_q1.csv) | [Q1](../../MA2026-entrega-parcial/05-sql/evidencias/q1.csv) | 27 |
| UF e categoria | [dax_q3.csv](evidencias/dax_q3.csv) | [Q3](../../MA2026-entrega-parcial/05-sql/evidencias/q3.csv) | 1394 |
| Meio de pagamento | [dax_q4.csv](evidencias/dax_q4.csv) | [Q4](../../MA2026-entrega-parcial/05-sql/evidencias/q4.csv) | 5 |
| Status do pedido | [dax_q5.csv](evidencias/dax_q5.csv) | [Q5](../../MA2026-entrega-parcial/05-sql/evidencias/q5.csv) | 7 |

## Evidências visuais

[Visão geral](evidencias/painel-1.png) · [Cidades e categorias](evidencias/painel-2.png) · [Pagamentos](evidencias/painel-3.png) · [Detalhe da UF](evidencias/painel-4.png) · [Resumo da conferência](evidencias/conferencia.png).

As quatro imagens do painel vêm da exportação nativa em PDF. A imagem de conferência vem do resumo separado de validação.
