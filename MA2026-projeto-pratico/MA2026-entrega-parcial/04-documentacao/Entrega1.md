# Hermes · vendas da Olist

## Problema e perguntas

Em quais regiões, UFs e cidades se concentram os pedidos e o valor dos produtos da Olist? Quais categorias lideram em cada localidade?

A análise considera todos os pedidos com itens, com filtro pelo status original. A data de referência é a data da compra. O valor em produtos soma o preço dos itens. Frete e valores pagos são apurados separadamente. A localização é a do cliente. O escopo vai de Excel a Power BI, com Power Query, Power Pivot e SQLite.

## Fontes e decisões

| Elemento | Definição |
| --- | --- |
| Item | Uma linha por pedido e sequência do item. O mesmo produto pode ocorrer várias vezes no pedido. |
| Pagamento | Uma linha por pedido e sequência do pagamento. Pode haver parcelas e mais de um meio por pedido. |
| Categoria | Cadastro de produtos da Olist. Os 1.603 itens sem categoria são preservados com o rótulo Sem categoria. |
| Localidade | UF e cidade da entrega cadastrada para o cliente. Em análises nacionais, identifique a cidade pelo par UF e cidade. |
| Período | De 4 de setembro de 2016 a 17 de outubro de 2018 no cadastro de pedidos. |

## Entregas

| Guia | Artefato e conferência |
| --- | --- |
| I · Excel | [Planilha e auditoria](../01-excel/README.md) com origem, tabela tratada, cadastros e auditoria. |
| II · Power Query | [Consultas e carga](../02-powerquery/README.md) com chaves preservadas, rejeições e totais. |
| III · Power Pivot | [Modelo e medidas](../03-powerpivot/README.md) com grão, relações e resultados esperados. |
| IV · SQL | [Banco e consultas](../../MA2026-entrega-final/02-bancodedados-sql/README.md) com DER, DDL, carga e cinco análises. |
| V · Power BI | [Projeto do painel](../../MA2026-entrega-final/04-powerbi-dashboard/README.md) com conexão ao SQLite, filtros e conferência. |

As etapas de VBA e API ficaram fora do escopo. A organização das pastas segue a estrutura já usada pelo repositório. Os cinco guias individuais definem os entregáveis e os critérios de validação. O Guia de Orientação e Evolução do Projeto Evolutivo de Dados está obsoleto. O projeto adapta os exemplos CaféData à base Olist.

## Cuidados na leitura dos números

O valor em produtos inclui pedidos de todos os status com itens, inclusive cancelados. A contagem distinta de pedidos pode se repetir entre categorias ou meios de pagamento. Compare os totais com a contagem distinta no próprio recorte. A base cobre vendas observadas pela Olist no período estudado.
