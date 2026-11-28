// Auditar
(fonte as table, chaves as list, linhaValida as function) as record =>
    let
        ComSituacao = Table.AddColumn(fonte, "motivo", each
            let Resultado = try linhaValida(_)
            in if Resultado[HasError] then "Erro de conversão" else if Resultado[Value] then null else "Campo obrigatório ou valor inválido", type nullable text),
        Validado = Table.SelectRows(ComSituacao, each [motivo] = null),
        Contagem = Table.Group(Validado, chaves, {{"ocorrencias", each Table.RowCount(_), Int64.Type}}),
        Duplicadas = Table.SelectRows(Contagem, each [ocorrencias] > 1),
        Unicas = Table.NestedJoin(Validado, chaves, Duplicadas, chaves, "Duplicata", JoinKind.LeftAnti),
        ComDuplicata = Table.NestedJoin(Validado, chaves, Duplicadas, chaves, "Duplicata", JoinKind.Inner),
        Diagnostico = Table.SelectColumns(ComSituacao, {"linha_origem", "motivo"}),
        Invalidas = Table.SelectRows(Diagnostico, each [motivo] <> null),
        LinhasDuplicadas = Table.AddColumn(Table.SelectColumns(ComDuplicata, {"linha_origem"}), "motivo", each "Chave repetida", type text)
    in
        [Dados = Table.RemoveColumns(Unicas, {"motivo", "Duplicata"}), Rejeitados = Table.Combine({Invalidas, LinhasDuplicadas})]
