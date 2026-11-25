# Etapa V · Painel Hermes

Abra [Hermes.pbip](Hermes.pbip) no Power BI Desktop para Windows. O projeto inclui quatro páginas, modelo semântico em modo Import, consultas M e quatro [medidas DAX](medidas.dax). Ele lê apenas as views do [SQLite da etapa IV](../02-bancodedados-sql/README.md).

## Conectar e exportar

1. Instale o driver SQLite3 ODBC de 64 bits e crie, no Administrador de Fontes de Dados ODBC de 64 bits, um DSN de usuário chamado `HermesSQLite` apontando para `hermes.db`. Se escolher outro nome, ajuste o parâmetro Power Query `DsnHermes`.
2. Abra o PBIP, autorize a conexão local e atualize os dados. Se sua instalação solicitar habilitar o formato de projeto ou o formato PBIR, habilite-os em **Opções > Recursos de visualização** e reabra o projeto.
3. Confira os resultados abaixo, filtre por UF e categoria e teste o detalhamento a partir do gráfico de UFs. Depois salve uma cópia em `Hermes_Dashboard.pbix` e exporte as páginas para `Hermes_Dashboard.pdf`.

[Hermes_Conferencia.pdf](Hermes_Conferencia.pdf) é a evidência estática gerada a partir das consultas SQLite. O PBIX e a exportação nativa do painel requerem o Power BI Desktop.

## Páginas

- **Visão geral** mostra valor, registros, pedidos distintos e valor médio por pedido, com UFs e evolução mensal.
- **Cidades e categorias** mostra o recorte conjunto, usando UF e cidade para distinguir municípios homônimos.
- **Pagamentos** mostra número de pedidos e valor de vendas associado ao meio único registrado no cache. O valor exibido representa os registros de venda do pedido, pois a fonte não traz valor pago.
- **Detalhe da UF** aceita drillthrough pelo campo UF e mostra municípios e categorias do recorte.

| Conferência | Valor esperado |
|---|---:|
| Valor das vendas | R$ 12.743.879,01 |
| Pedidos distintos com vendas | 98.665 |
| Registros consolidados de venda | 102.424 |
| Valor médio por pedido | R$ 129,16 |
| UF SP | R$ 4.878.793,68 |
| Meio registrado Cartao de Credito | 74.883 pedidos |

O painel reflete o cache escolhido de `Versao1_PowerQuery.xlsx`, que tem 10.226 linhas a menos do que a fonte de itens Olist. Uma seleção de categoria recalcula os pedidos distintos no recorte. Somar contagens distintas de categorias pode contar novamente pedidos com mais de uma categoria.

As definições PBIR foram verificadas contra os esquemas publicados pela Microsoft e as views foram testadas via ODBC no Linux. A atualização no Desktop, a renderização dos visuais e as exportações nativas ainda exigem validação no Windows.
