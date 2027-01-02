# Atualizador local do Ato I 1.6.0

Para jogar, basta o pacote `Atualizar-Ecos.zip` e uma edição original do jogo. Python e Go são usados exclusivamente na criação do atualizador.

| Versão anterior | Arquivos originais aceitos |
|---|---|
| Duas edições de quatro partes | `Echoes.exe`, ZIP completo ou `Ecos.zip.001` / `Ecos-101.zip.001` com os demais volumes |
| Ato I 1.1, 1.2, 1.2.1, 1.3.0, 1.4.0 e 1.5.0 | `Ecos.exe`, ZIP completo ou primeiro volume `.001` com os demais volumes |

Extraia o pacote da atualização em uma pasta nova. Abra `Atualizar.exe` e aponte para o jogo antigo. No caso de um ZIP dividido, mantenha todos os volumes juntos, com os nomes originais, e selecione o primeiro, terminado em `.001`. O programa monta uma cópia nova em `Ecos-1.6.0\Ecos.exe` junto ao atualizador. A pasta de origem e o perfil de Lucas permanecem intocados. A seleção também aceita o ZIP completo da edição anterior.

## Gerar a partir de exportações próprias

Use Python 3.10 ou posterior e o Go 1.24 ou posterior. Todas as bibliotecas usadas pertencem à distribuição padrão dessas ferramentas. A partir da raiz do projeto, ajuste os caminhos das duas exportações. Para gerar novamente, escolha uma nova pasta de trabalho.

```powershell
$Antigo = "C:\Jogos\Ato-I-1.1\Ecos.exe"
$Novo = (Resolve-Path .\build\Ecos.exe).Path
$Trabalho = Join-Path $env:TEMP ("SantaMonica-" + [guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $Trabalho | Out-Null
Copy-Item .\tools\update\app_windows.go $Trabalho
python .\tools\update\build_delta.py $Antigo $Novo "$Trabalho\ecos.delta"
if ($LASTEXITCODE -ne 0) { throw "Falha ao criar o pacote de diferenças" }
Push-Location $Trabalho
$env:GOARCH = "amd64"
$env:GOOS = "windows"
$env:CGO_ENABLED = "0"
go build -trimpath -buildvcs=false -ldflags "-H windowsgui -s -w -buildid=" -o Atualizar.exe app_windows.go
if ($LASTEXITCODE -ne 0) { throw "Falha na compilação" }
$Processo = Start-Process -FilePath .\Atualizar.exe -ArgumentList ("--teste " + '"' + $Antigo + '"') -Wait -PassThru
if ($Processo.ExitCode -ne 0) { throw "Falha na aplicação" }
$Gerado = (Get-FileHash .\Ecos-1.6.0\Ecos.exe -Algorithm SHA256).Hash
if ($Gerado -ne (Get-FileHash $Novo -Algorithm SHA256).Hash) { throw "Resultado diferente" }
Pop-Location
Write-Output $Trabalho
```

Para criar um único atualizador com várias bases, passe as versões anteriores em sequência antes dos dois últimos argumentos de `build_delta.py`. Cada base precisa ser um executável extraído. A ferramenta grava `ecos.delta` uma vez. Esse arquivo é incorporado pelo compilador do Go. A distribuição reúne o atualizador, as instruções e as licenças.

## Verificação e limites

A identificação usa o tamanho e o SHA-256 do arquivo completo. A receita compactada com zlib possui um bloco literal ou uma posição de cópia por base aceita. O programa valida os limites, o tamanho e o SHA-256 do resultado antes de publicar o arquivo temporário como `Ecos.exe`. Uma pasta de destino já ocupada impede a publicação.

O atualizador lê até oito volumes numerados e ZIPs de até 190 MiB no total. A aplicação sobre arquivos divididos usa temporariamente algumas centenas de megabytes de RAM. Somente os bytes do executável esperado participam da atualização. Nenhum nome interno do ZIP vira caminho de saída. O jogo permanece fechado após a construção.

`--teste` usa o mesmo código de validação, sem abrir janelas. O código de saída é **0** para sucesso, **2** para origem incompatível ou incompleta, **3** para destino ocupado, **4** para falha de gravação ou de abertura da janela e **5** para receita inválida. A saída da janela por cancelamento também retorna 0 e preserva o estado anterior.

O programa funciona localmente e não solicita privilégios administrativos. Os binários desta edição independente não possuem assinatura digital. Confira a origem dos arquivos e mantenha as proteções do sistema ativas.
