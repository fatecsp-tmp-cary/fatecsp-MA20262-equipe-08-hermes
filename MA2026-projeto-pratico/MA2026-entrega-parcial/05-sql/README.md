# Hermes · Varejo | Etapa IV · SQLite

O banco persiste a saída tratada da [Etapa II](../02-powerquery/README.md) e fornece as views da Etapa V. Os valores monetários usam centavos inteiros. Os CSVs em [csv/](csv/) representam as cinco tabelas da carga validada, com valores já convertidos para o formato do banco. `carga.csv` registra os totais de origem e o SHA-256 da versão da planilha usada para a carga publicada.

## Recriar um banco vazio

Entre na pasta desta etapa e use o console `sqlite3` 3.37 ou posterior. Escolha um nome ainda inexistente para o arquivo.

```sh
sqlite3 -bail hermes-recriado.db ".read hermes_ddl.sql" ".read hermes_carga.sql" ".read hermes_views.sql"
sqlite3 -header hermes-recriado.db ".read hermes_conferencia.sql"
sqlite3 -header hermes-recriado.db ".read hermes_consultas.sql"
```

Na conferência, a integridade deve retornar `ok`, a inspeção de chaves estrangeiras deve retornar zero linhas e as diferenças de totais e calendário devem ser zero.

## DER

![Diagrama entidade-relacionamento](docs/diagrama_er.png)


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

Referência externa: Guia Prático da Etapa IV, pp. 38–48 e 55–56.

A carga das abas brutas e a da Etapa II foram comparadas nos dois sentidos com `EXCEPT` nas cinco tabelas. Todas as linhas coincidiram no SQLite 3.50.4. As cinco consultas e os quatro resultados de conferência também reproduziram os CSVs versionados. O desempate em rankings usa as chaves geográficas, e a consulta de cidades retorna as 20 primeiras linhas.

Os resultados das cinco consultas analíticas e das verificações de integridade, chaves, totais e calendário estão em [evidencias/](evidencias/), junto com a [estrutura das tabelas](evidencias/estrutura.png) e o [plano de Q5](evidencias/plano_q5.png). Os CSVs foram exportados do banco versionado, na ordem dos comandos de cada script.
