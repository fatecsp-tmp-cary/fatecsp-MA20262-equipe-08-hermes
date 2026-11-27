// LerAba
(arquivo as text, aba as text) as table =>
    let
        ExcelOrigem = Excel.Workbook(File.Contents(pPastaDados & arquivo), null, true),
        Cabecalhos = Table.PromoteHeaders(ExcelOrigem{[Item = aba, Kind = "Sheet"]}[Data]),
        Linhas = Table.AddIndexColumn(Cabecalhos, "linha_origem", 2, 1, Int64.Type)
    in
        Linhas
