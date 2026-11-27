# Etapa IV · SQLite

O script [carregar.py](carregar.py) executa o DDL e as views e insere os dados usando DML parametrizado. A entrada da carga é a saída salva da [Etapa II](../02-powerquery/README.md). Valores monetários são gravados em centavos inteiros.

## Executar

Na pasta desta etapa, com Python 3.11+ e SQLite 3.37+:

```sh
python -m pip install -r requirements.txt
python carregar.py
sqlite3 -header hermes.db < hermes_conferencia.sql
sqlite3 -header hermes.db < hermes_consultas.sql
```

`python carregar.py --fonte CAMINHO --saida CAMINHO` aceita uma cópia da Etapa II. `--dados PASTA` carrega as abas brutas dos cinco XLSX para uma validação independente. A carga gera o banco temporariamente, verifica integridade e totais e só então substitui a saída. Feche o banco em outros aplicativos antes de recarregar.

## DER

```mermaid
erDiagram
    CLIENTE ||--o{ PEDIDO : identifica
    PEDIDO ||--o{ ITEM_PEDIDO : contem
    PRODUTO ||--o{ ITEM_PEDIDO : descreve
    PEDIDO ||--o{ PAGAMENTO : recebe
```

| Tabela | Chave primária | Chaves estrangeiras |
| --- | --- | --- |
| cliente | id_cliente | |
| pedido | id_pedido | id_cliente |
| produto | id_produto | |
| item_pedido | id_pedido, id_item | id_pedido, id_produto |
| pagamento | id_pedido, id_pagamento | id_pedido |

As views `pbi_*` fornecem pedidos com localidade, itens, pagamentos, produtos e calendário da compra. Consulte [DDL](hermes_ddl.sql), [views](hermes_views.sql), [consultas analíticas](hermes_consultas.sql) e [batimento](hermes_conferencia.sql). A tabela `carga` guarda o SHA-256 da origem e os totais esperados.

| Conferência | Resultado |
| --- | ---: |
| Pedidos com itens | 98.666 |
| Itens | 112.650 |
| Valor em produtos | R$ 13.591.643,70 |
| Frete | R$ 2.251.909,54 |
| Lançamentos de pagamento | 103.886 |
| Valor pago | R$ 16.008.872,12 |
| Dias no calendário | 774 |
| Itens sem categoria | 1.603 |

[Guia individual da Etapa IV, pp. 38–48 e 55–56](../04-documentacao/guias/FatecSP_MA_Guia_Etapa5_SQL_CafeData.pdf#page=38)

A carga das abas brutas e a da Etapa II foram comparadas nos dois sentidos com `EXCEPT` nas cinco tabelas. Todas as linhas coincidiram no SQLite 3.50.4. As cinco consultas e os quatro resultados de conferência também reproduziram os CSVs versionados. O desempate em rankings usa as chaves geográficas, e a consulta de cidades retorna as 20 primeiras linhas.

Os resultados das cinco consultas analíticas e das verificações de integridade, chaves, totais e calendário estão em [evidencias/](evidencias/). Os CSVs foram exportados do banco versionado, na ordem dos comandos de cada script.
