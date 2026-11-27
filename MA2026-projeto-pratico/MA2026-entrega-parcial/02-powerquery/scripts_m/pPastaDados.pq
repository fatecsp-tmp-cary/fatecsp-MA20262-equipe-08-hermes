let
        Pasta = Text.Trim(Excel.CurrentWorkbook(){[Name = "ConfiguracaoHermes"]}[Content]{0}[Column1])
    in
        if Pasta = "" then error "Informe a pasta dos arquivos de origem em ConfiguracaoHermes."
        else Text.TrimEnd(Pasta, {"\", "/"}) & "\"
