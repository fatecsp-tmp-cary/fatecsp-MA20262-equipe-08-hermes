param(
    [string]$Banco = (Join-Path $PSScriptRoot '../../MA2026-entrega-parcial/05-sql/hermes.db')
)

$ErrorActionPreference = 'Stop'
$arquivo = Get-Item -LiteralPath $Banco
if ($arquivo.PSIsContainer -or $arquivo.FullName.Contains(';')) {
    throw 'Informe um arquivo SQLite cujo caminho não contenha ponto e vírgula.'
}

$conexao = "Driver={SQLite3 ODBC Driver};Database=$($arquivo.FullName);ReadOnly=1;"
$odbc = [System.Data.Odbc.OdbcConnection]::new($conexao)
try {
    $odbc.Open()
    $consulta = $odbc.CreateCommand()
    try {
        foreach ($view in 'pbi_vendas', 'pbi_pedidos', 'pbi_produtos', 'pbi_calendario', 'pbi_pagamentos') {
            $consulta.CommandText = "SELECT COUNT(*) FROM $view"
            Write-Host "$view = $($consulta.ExecuteScalar())"
        }
    }
    finally {
        $consulta.Dispose()
    }
}
finally {
    $odbc.Dispose()
}
$conexao
