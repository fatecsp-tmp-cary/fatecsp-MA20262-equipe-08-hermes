# Hermes · Varejo | Etapa II · Power Query

Abra [Hermes_02_PowerQuery.xlsx](Hermes_02_PowerQuery.xlsx). Em **Dados > Consultas e Conexões > Editar**, ajuste o parâmetro de texto `pPastaDados` para o caminho absoluto da pasta externa `Hermes-insumos-Olist`, com barra ao final. Use **Dados > Atualizar Tudo**. Confira **Conferencia** e **Rejeitados** e salve o resultado para as etapas III e IV.

Os valores decimais de origem usam ponto e são convertidos com localidade `en-US`. Compras e aprovações usam o tipo data. Cidades são padronizadas, CEPs ficam como texto de cinco posições e categorias ausentes recebem `Sem categoria`. As fontes já estão no formato longo. Cada chave repetida ou linha com campo obrigatório inválido fica na lista de rejeitados com o arquivo, a linha e o motivo.

| Tabela | Grão | Linhas esperadas |
| --- | --- | ---: |
| F_vendas | Pedido e sequência do item | 112.650 |
| D_pagamentos | Pedido e sequência do pagamento | 103.886 |
| D_pedidos | Pedido | 99.441 |
| D_clientes | Cliente cadastrado no pedido | 99.441 |
| D_categorias | Produto | 32.951 |
| Rejeitados | Ocorrência na origem | 0 |

Os itens somam R$ 13.591.643,70 em produtos e R$ 2.251.909,54 em frete. Os pagamentos somam R$ 16.008.872,12 no recorte completo da tabela de pagamentos. As sete consultas de saída foram atualizadas no Excel Desktop com o parâmetro desta revisão. As contagens e os totais reconciliaram com as evidências publicadas, com zero rejeições.

Referência externa: Guia Prático da Etapa II, pp. 4–6 e 31–36.

As expressões por consulta estão em [scripts_m/](scripts_m/). O nome de cada arquivo identifica a expressão a cadastrar, incluindo as funções auxiliares. A [fato tratada](dados_limpos/F_vendas.csv) e a [conferência](evidencias/Conferencia.csv) foram exportadas das tabelas salvas no XLSX.

## Insumos para atualizar

A pasta irmã do repositório, `Hermes-insumos-Olist`, preserva as cinco planilhas de entrada originais. Ao copiar o projeto para outra máquina, copie essa pasta junto. Para propagar mudanças na Etapa I, copie [Hermes_01_Excel.xlsx](../01-excel/Hermes_01_Excel.xlsx) para essa pasta com o nome `Lista de vendas.xlsx`. As demais entradas são `Lista de clientes.xlsx`, `Lista de pedidos.xlsx`, `Lista de categorias.xlsx` e `Lista de pagamentos.xlsx`.

O recorte de varejo usa pedidos, produtos, clientes e pagamentos da Olist. Os totais por UF, cidade e categoria usam a localização do cliente e a data da compra. A base contém vendas observadas, sem metas comerciais fornecidas.
