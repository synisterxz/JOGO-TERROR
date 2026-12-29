# Como verificar o Ato I

## Resultados da edição 1.2.0

Use o Godot 4.8 estável, edição Standard, revisão 6b1d9928d. O teste de percurso da edição 1.2 inclui os novos objetos de papel no mundo. Foram verificadas as duas faces dos documentos, as duas opções de idioma, a retomada da partida e a conclusão do ato.

| Teste | O que confere | Resultado |
|---|---|---|
| Mechanisms | Mecanismos, alternância de idioma, resolver, gravar e reconstruir | 26 desafios da história e 14 rolos, sem falhas |
| Reach | Volumes que o RayCast3D alcança em pontos livres | 64 de 64 |
| Systems | Portão, galpão, portas da frente, do patamar, dos fundos e do porão, pilhas, agachamento, aves e tempestade | 39 verificações, trovão aos 60 passos físicos para 343 m |
| SaveGame | Retomar posições e objetos, pilhas, painel incompleto, tempos, fita marcada e recuperação de um arquivo danificado | 55 verificações em perfil separado, incluindo os cartões da mesa e o fio do painel |
| LegacySave | Abrir um ponto de retomada gerado pelo projeto 1.1 e conferir os 27 registros, a fita, a pilha, os cartões e os oito versos | 25 verificações, incluindo salvar na 1.2 e abrir novamente |
| ActI | Interação, tempestade, áudio, entrada, gerador, clímax e conclusão. Salta os trechos entre pontos de interesse | 60 interações e encerramento correto |
| Traversal | Executa a mesma sequência a pé, com colisão, dirigindo o personagem pela entrada normal | 2.753 m, 60 interações, 13 corvos contabilizados no evento e 30 passos físicos da presença no vidro |
| Menu | Ponteiro, botões, janela 4:3, retrato, tela larga, início da partida e pausa | 93 verificações em Vulkan |
| Tapes | Recortar, inverter, comparar a montagem por amostra e reproduzir | 392 verificações em Vulkan, 5.476.800 amostras compatíveis |
| Photos | Quatro fotografias, rotação, troca, faixas, zoom e evidência recebida | 184 verificações em Vulkan |
| Notebook | Abrir evidências e mapa a partir da bancada, voltar com B, navegar pelas 14 fitas e resolver | 273 verificações em Vulkan |
| Folio | Filtros, versos, ampliação, marcadores, trilhas, portão, planta e enquadramento após o zoom | 1.274 verificações em Vulkan, inclusive 316 composições de texto |
| Panels | Botões, foco, valores e arraste, inventário e instrumentos em dois idiomas | 281 verificações em Vulkan |
| Printed | Envelope, livros, desenho, cartões, posições e fio vermelho vistos na cena jogável | 18 verificações sem janela e mais 8 capturas em Vulkan |

O arquivo sintético `tests/fixtures/ato-i-1.1.json` foi escrito por `ActState.commit()` a partir do pacote anterior, com 41min42s no contador de ensaio e uma troca de cartões feita. O teste coloca uma cópia em um perfil temporário e verifica que apenas abrir o arquivo mantém todos os bytes intactos.

Os números da interface acima incluem capturas e eventos do ponteiro. Rodar sem janela ou omitir o diretório de capturas reduz a quantidade de verificações. O teste de menu requer uma janela e Vulkan.

## Executar as verificações no projeto

Abra PowerShell na pasta do `project.godot` e informe a localização do Godot 4.8 instalado. Para conferir o projeto sem janela, use os comandos abaixo.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
& $Godot --headless --path . --import
if ($LASTEXITCODE -ne 0) { throw "Erro de importação" }
$Testes = "Mechanisms","Reach","Systems","SaveGame","LegacySave","ActI","Tapes","Photos","Notebook","Folio","Panels","Printed","Traversal"
foreach ($Teste in $Testes) {
    & $Godot --headless --path . --fixed-fps 60 --script "res://tests/$Teste.gd"
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para conferir os desenhos e as ações do mouse, use os testes com janela. `--audio-driver Dummy` permite executá-los sem saída de áudio.

```powershell
$Fotos = Join-Path $env:TEMP "Ecos-Ato-I-capturas"
New-Item -ItemType Directory -Path $Fotos -Force | Out-Null
foreach ($Teste in "Menu","Photos","Tapes","Notebook","Folio","Panels","Printed") {
    & $Godot --path . --rendering-driver vulkan --audio-driver Dummy --disable-vsync --fixed-fps 60 --script "res://tests/$Teste.gd" -- $Fotos
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para o caminho automático na velocidade do relógio, faça uma passagem separada.

```powershell
& $Godot --headless --path . --max-fps 60 --script res://tests/Traversal.gd
```

## Executável de Windows

O executável entregue foi gerado em modo Release x86-64, com o pacote de dados embutido. A verificação do menu e da entrada no mundo foi feita no próprio executável via Wine e Vulkan com llvmpipe. A arte e o retângulo do menu mediram 1920 × 1080. A diferença entre a maior e a menor luminância na amostragem da região da imagem foi 0,916. O teste rejeita fundo plano. A estrada carregou 2.795 árvores, 64 alvos, 60 sons e 14 rolos.

No PowerShell, a partir da pasta do executável, rode o diagnóstico opcional e confira as imagens no perfil local.

```powershell
$Jogo = Start-Process -FilePath .\Ecos.exe -ArgumentList "--","--verify-act1","--pictures" -PassThru -Wait
$Jogo.ExitCode
$Perfil = Join-Path $env:APPDATA "Godot\app_userdata\Echoes of Santa Mônica"
Get-ChildItem -Path $Perfil -Filter "ato-i-*.png"
```

O diagnóstico produziu oito imagens de 1920 × 1080 e terminou com código 0. Além da arte da tela inicial, ele abriu o mapa externo, a planta, o envelope, o verso, a carta de Helena e o leitor. Iniciar normalmente abre o jogo sem executar a verificação.

### Atualização local e entrega

A aplicação da atualização foi verificada no Wine com oito entradas válidas. O teste incluiu os executáveis das duas edições antigas, os volumes iniciados por `Ecos.zip.001` e `Ecos-101.zip.001`, o `Ecos.exe` do Ato I 1.1 em ambas as variantes, o ZIP do Ato I 1.1 e sua versão em partes. A janela de seleção do atualizador geral também foi exercitada com as quatro partes originais. Cada tentativa válida gerou o mesmo executável Release de 236.191.016 bytes. O teste de abertura do jogo reconstituído passou.

Três entradas incompatíveis ou incompletas foram recusadas. Um destino ocupado permaneceu intacto. As cinco partes novas do pacote completo foram testadas com 7-Zip. O SHA-256 do executável extraído é `6f84a11c7213e8a54ccf2bf6ce50414f0880f6e1654471a5fb70b84d8e3c2ebf`. Consulte [a especificação da atualização](../tools/update/README.md) para recriar a operação a partir de exportações próprias.

Na edição 1.1, uma exportação separada de teste para Windows incluiu o roteiro de caminhada e usou o modelo Release sob Wine, sem renderização. Tanto o teste acelerado quanto o de velocidade normal terminaram com zero falhas. O Jolt avisou uma vez sobre a fila de trabalho no teste acelerado. O aviso não apareceu no percurso em tempo real. Na verificação visual da 1.2, o Wine registrou suporte incompleto à fila de eventos do Windows e à leitura do branco SDR. As imagens foram gravadas corretamente. Esses testes não medem a taxa de quadros em uma placa física nem substituem uma sessão em Windows nativo.

## Duração e roteiro de teste humano

O percurso automático usa um algoritmo para caminhar, conhece os pontos e as respostas e não para para ler ou ouvir os registros. Mediu **19min49s no relógio do jogo**. Isso mede o tempo desse roteiro. A meta de duas horas para uma primeira partida permanece sem confirmação humana. Nenhum portão é liberado por um tempo mínimo de espera para alongar a sessão.

| Trecho | Meta de projeto | Roteiro com soluções conhecidas |
|---|---:|---:|
| Estrada até abrir o portão | 30 min | 4min37s |
| Quintal até cruzar a porta da casa | 40 min | 13min36s |
| Casa até o fim do ato | 50 min | 1min36s |
| Total | 120 min | 19min49s |

Para medir uma primeira partida, entregue a uma pessoa que desconhece os enigmas apenas o jogo e o guia de controles. Peça que explore como preferir. Observe em que locais a pessoa volta por ter perdido a orientação e em quais para para ler, escutar ou pensar. Na tela final, anote o tempo de cada trecho, o total e as fitas restauradas. Registre separadamente pausas fora do jogo, número de consultas às dicas e erros de interação. Repita com jogadores diferentes antes de anunciar uma duração típica.

A pausa comum congela o relógio. O caderno conta leitura e ajustes por até dois minutos sem entrada. As cenas do ato e o deslocamento no mundo contam normalmente. A exploração após o encerramento preserva os tempos finais.

## Vídeo da interface 1.2

`tests/InterfaceTour.gd` carrega a abertura, move Lucas até o carro com os controles reais, acende a lanterna e examina o envelope. A partir daí a câmera fica pausada. O vídeo usa o último quadro da estrada como fundo da interface e dois cortes escuros para passar ao estágio do portão e depois ao térreo. Os controles de mapa, seleção, filtro, verso e ampliação são os do jogo. Os saltos existem somente na demonstração, em perfil de ensaio. A gravação do jogo inclui áudio ambiente e efeitos.

```powershell
$Filme = Join-Path $env:TEMP "Visita-Santa-Monica.avi"
& $Godot --path . --rendering-driver vulkan --disable-vsync --fixed-fps 24 --write-movie $Filme --script res://tests/InterfaceTour.gd
if ($LASTEXITCODE -ne 0) { throw "Erro na gravação" }
```

### Vídeo da edição anterior

O MP4 de 28,58 s foi capturado em duas tomadas no Godot. A primeira mostra a chegada e o envelope. A segunda começa com a alameda energizada e a chave já recuperada. A gravação usa movimento e colisão do jogo, com comandos roteirizados de `tests/Walkthrough.gd`. O único corte entre os dois locais omite a investigação externa. O clipe foi gerado antes dos últimos ajustes de mapa e álbum. A entrega usa 960 × 540, 24 quadros por segundo, H.264 e som estéreo AAC.
