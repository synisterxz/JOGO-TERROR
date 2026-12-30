# Como verificar o Ato I

## Resultados da edição 1.3.0

Use o Godot 4.8 estável, edição Standard, revisão 6b1d9928d. O roteiro a pé percorre a estrada, o sítio e o térreo. Testes específicos cobrem também a música da abertura, os alfinetes, os dois idiomas e a retomada de uma partida iniciada na versão 1.1.

| Teste | O que confere | Resultado |
|---|---|---|
| Forest | Medição da base de cada instância sobre os triângulos do terreno, colisão do tronco e conexão entre casca e folhas | 2.362 árvores, 28 na alameda, 26.644 plantas baixas e 148 recortes das copas |
| Supports | Duas patas por ave contra a malha em cena, terminais dos cabos, lona, couro e teias | 40 contatos, diferença máxima de 11,46 mm e 31 superfícies verificadas |
| Crossings | Entrar, soltar o ferrolho, sair, salvar dos dois lados e entrar de novo | 100 verificações, apenas uma batida de porta |
| Fieldwork | Arrastar peças, desfazer, cancelar, remontar o guincho, girar a manivela, operar instrumentos e jogar pelo teclado | 57 verificações sem janela e 71 em Vulkan |
| Finds | Recompensas únicas, largura das pistas nos dois idiomas, atalhos, mapa, trilha, paginação, peças instaladas e fichas | 340 verificações sem janela e 409 em Vulkan, 45 itens |
| Mechanisms | Mecanismos, alternância de idioma, resolver, gravar e reconstruir | 30 mecanismos e 14 rolos opcionais, sem falhas |
| Reach | Volumes que o RayCast3D alcança em pontos livres | 64 de 64 |
| Systems | Portão, galpão, portas da frente, do patamar, dos fundos e do porão, pilhas, agachamento, aves e tempestade | 39 verificações, trovão aos 60 passos físicos para 343 m |
| SaveGame | Retomar posições e objetos, pilhas, painel incompleto, tempos, destino marcado e recuperação de um arquivo danificado | 59 verificações em perfil separado, incluindo os cartões da mesa e o fio do painel |
| LegacySave | Abrir um ponto de retomada gerado pelo projeto 1.1 e conferir os 27 registros, a fita, a pilha, os cartões e os oito versos | 30 verificações, incluindo atualizar e reabrir com um alfinete no térreo e um verso já lido |
| ActI | Interação, tempestade, áudio, entrada, gerador, clímax e conclusão. Salta os trechos entre pontos de interesse | 61 interações e encerramento correto |
| Traversal | Executa a mesma sequência a pé, com colisão, dirigindo o personagem pela entrada normal | 2.940 m, 61 interações, 13 corvos contabilizados no evento e 30 passos físicos da presença no vidro |
| Menu | Ponteiro, botões, janela 4:3, retrato, tela larga, início da partida e pausa | 86 verificações em Vulkan |
| Tapes | Recortar, inverter, comparar a montagem por amostra e reproduzir | 392 verificações em Vulkan, 5.476.800 amostras compatíveis |
| Photos | Quatro fotografias, rotação, troca, faixas, zoom e evidência recebida | 158 verificações sem janela |
| Notebook | Abrir evidências e mapa a partir da bancada, voltar com B, navegar pelas 14 fitas e resolver | 297 verificações em Vulkan |
| Folio | Filtros, versos, ampliação, marcadores, trilhas, portão, planta e enquadramento após o zoom | 1.275 verificações em Vulkan, inclusive 316 composições de texto |
| Panels | Botões, foco, valores e arraste, inventário e instrumentos em dois idiomas | 301 verificações em Vulkan |
| Printed | Envelope, livros, desenho, cartões, posições e fio vermelho vistos na cena jogável | 18 verificações sem janela |
| Caderno | Volume da música, silêncio, alfinetes nas duas folhas, leitura em sequência, documentos e dados inválidos | 60 sem janela e 70 em Vulkan com janela de 1600 × 900 e de 1024 × 768 |
| Retorno | Iniciar, consultar a planta e a carta, cancelar e confirmar a volta ao menu, conferir o fundo e sair | 20 verificações em Vulkan |

O arquivo sintético `tests/fixtures/ato-i-1.1.json` foi escrito por `ActState.commit()` a partir do pacote anterior, com 41min42s no contador de ensaio e uma troca de cartões feita. O teste coloca uma cópia em um perfil temporário e verifica que apenas abrir o arquivo mantém todos os bytes intactos.

Os números da interface acima incluem capturas e eventos do ponteiro. Rodar sem janela ou omitir o diretório de capturas reduz a quantidade de verificações. O teste de menu requer uma janela e Vulkan.

## Executar as verificações no projeto

Abra PowerShell na pasta do `project.godot` e informe a localização do Godot 4.8 instalado. Para conferir o projeto sem janela, use os comandos abaixo.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
& $Godot --headless --path . --import
if ($LASTEXITCODE -ne 0) { throw "Erro de importação" }
$Testes = "Forest","Supports","Finds","Fieldwork","Crossings","Mechanisms","Reach","Systems","SaveGame","LegacySave","ActI","Tapes","Photos","Notebook","Folio","Panels","Caderno","Printed","Traversal","Walkthrough","InterfaceTour","FieldTour"
foreach ($Teste in $Testes) {
    & $Godot --headless --path . --fixed-fps 60 --script "res://tests/$Teste.gd"
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para conferir os desenhos e as ações do mouse, use os testes com janela. `--audio-driver Dummy` permite executá-los sem saída de áudio.

```powershell
$Fotos = Join-Path $env:TEMP "Ecos-Ato-I-capturas"
New-Item -ItemType Directory -Path $Fotos -Force | Out-Null
foreach ($Teste in "Menu","Finds","Fieldwork","Photos","Tapes","Notebook","Folio","Panels","Caderno","Printed","Retorno") {
    & $Godot --path . --rendering-driver vulkan --audio-driver Dummy --disable-vsync --fixed-fps 60 --script "res://tests/$Teste.gd" -- $Fotos
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para o caminho automático na velocidade do relógio, faça uma passagem separada.

```powershell
& $Godot --headless --path . --max-fps 60 --script res://tests/Traversal.gd
```

## Executável de Windows

O executável foi exportado em modo Release x86-64, versão 1.3.0.0, com os dados embutidos. O registro de exportação confirma 19 cenas, 42 scripts de jogo, 10 shaders, 60 materiais de base e 75 arquivos de áudio. As duas artes de chegada e as três fontes da v1 conferem com os [resumos originais](PORT.md). A verificação do menu e da entrada no mundo foi feita no próprio executável via Wine e Vulkan com llvmpipe. A arte e o retângulo do menu mediram 1920 × 1080. A diferença entre a maior e a menor luminância na amostragem da região da imagem foi 0,917. O teste rejeita fundo plano. A estrada carregou 2.362 árvores, 64 alvos, 60 sons e 14 rolos. O diagnóstico também confirma o tema de 58 segundos no canal Music, um alfinete por folha e a mudança de dois para um verso por ler. A etapa de campo confere 17 objetos de cena, quatro bancadas retomadas, saída e retorno pela porta e o guincho instalado.

No PowerShell, a partir da pasta do executável, rode o diagnóstico opcional e confira as imagens no perfil local. A opção `--pictures` grava novamente os arquivos `ato-i-*.png` do diagnóstico. A partida e as preferências permanecem intactas.

```powershell
$Jogo = Start-Process -FilePath .\Ecos.exe -ArgumentList "--","--verify-act1","--pictures" -PassThru -Wait
$Jogo.ExitCode
$Perfil = Join-Path $env:APPDATA "Godot\app_userdata\Echoes of Santa Mônica"
Get-ChildItem -Path $Perfil -Filter "ato-i-*.png"
```

O diagnóstico produziu 14 imagens de 1920 × 1080 e terminou com código 0. As capturas mostram o menu, a estrada, o mapa antes e depois do alfinete, o envelope nos dois lados, a planta, a carta de Helena, o leitor ampliado, o arquivo de cartas, o próximo verso por ler, o mapa das peças, a bolsa e o guincho. As 14 imagens tinham conteúdos distintos e os arquivos de progresso e preferências ficaram intactos. O programa também passou no modo sem janela. Iniciar normalmente abre o jogo sem executar a verificação.

### Atualização local e entrega

O jogo, a atualização e a gravação têm [resumos SHA-256 publicados](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.3.0/SHA256.txt). Para comparar o valor de um pacote no PowerShell, use `Get-FileHash .\Ecos-Windows-x64.zip -Algorithm SHA256`.

Os dois ZIPs passaram nos testes de integridade de `zipfile` e 7-Zip. O SHA-256 do `Ecos-1.3.0\Ecos.exe` extraído é `b45b908775f3a8169bc30f6391ba4ed9b608ca7f18521d83946acd187fbdd517`. O executável tem 237.596.088 bytes e não depende de um arquivo PCK separado.

O atualizador foi executado no Wine com dez entradas válidas das cinco versões anteriores. Foram usados o executável e a primeira parte de cada edição original, o executável, o ZIP e o primeiro volume de 1.1, o ZIP e o primeiro volume de 1.2 e o ZIP de 1.2.1. Todos os caminhos produziram o mesmo executável. Um teste adicional abriu a caixa de seleção do atualizador extraído, escolheu `Ecos.zip.001` e confirmou o mesmo resumo.

O programa recusou dois conjuntos incompletos e um executável incompatível. O destino já ocupado permaneceu intacto. As origens mantiveram seus resumos SHA-256. Veja [como gerar e testar a atualização](../tools/update/README.md).

Uma importação limpa a partir dos arquivos versionados, sem a pasta `.godot`, preservou o conteúdo original dos arquivos. O roteiro a pé terminou com zero falhas. Em alguns testes acelerados com `--fixed-fps 60`, o Jolt avisou que aguardava a liberação de tarefas de física. A repetição de `ActI.gd` limitada a 60 quadros por segundo com `--max-fps 60` completou as 61 interações sem o aviso. O diagnóstico do executável também não registrou esse aviso.

O Wine registrou suporte incompleto a `CreateDispatcherQueueController` e à leitura do branco SDR. O jogo concluiu todas as verificações. Os testes com renderização por software não medem o desempenho em uma placa de vídeo física. A validação em Windows nativo permanece pendente.

## Duração e roteiro de teste humano

O roteiro `Traversal.gd` percorre o mapa com colisão. Ele conhece as respostas e não para para ler ou ouvir. Na versão anterior, a primeira visita ocorria por volta de 18min13s nesse roteiro. Em 1.3.0, a entrada aconteceu com **1min12s e 157 m percorridos**. O tempo da investigação externa passou para depois do bilhete de Helena. O percurso inclui paradas opcionais. Estes tempos medem apenas o teste automatizado.

| Evento | Relógio do jogo | Caminho acumulado |
|---|---:|---:|
| Entrar na casa | 01min12s | 157 m |
| Sair para buscar as peças | 01min25s | 173 m |
| Voltar à casa depois do poço | 19min45s | 2.797 m |
| Encerrar o ato | 21min12s | 2.940 m |

Para medir uma primeira partida, entregue a uma pessoa que desconhece os enigmas apenas o jogo e o guia de controles. Peça que explore como preferir. Observe em que locais a pessoa volta por ter perdido a orientação e em quais para para ler, escutar ou pensar. Na tela final, anote o tempo de cada trecho, o total e as fitas restauradas. Registre separadamente pausas fora do jogo, número de consultas às dicas e erros de interação. Repita com jogadores diferentes antes de anunciar uma duração típica.

A pausa comum congela o relógio. O caderno conta leitura e ajustes por até dois minutos sem entrada. As cenas do ato e o deslocamento no mundo contam normalmente. A exploração após o encerramento preserva os tempos finais.

## Vídeo do percurso e das bancadas em 1.3.0

[Assistir à captura de 29,1 segundos](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.3.0/Gameplay-1.3.0.mp4). `tests/FieldTour.gd` controla o jogo em perfil de teste e corta o deslocamento entre pontos para mostrar a alameda, a saída da casa, a escolha das peças, os instrumentos, a bolsa e a montagem do guincho. A cópia de captura usa 1280 × 720. O vídeo tem 582 quadros a 20 quadros por segundo, H.264 e áudio AAC estéreo a 48 kHz com ajuste de nível. O executável usa 1920 × 1080.

```powershell
$Filme = Join-Path $env:TEMP "Regresso-Santa-Monica.avi"
& $Godot --path . --rendering-driver vulkan --disable-vsync --fixed-fps 20 --write-movie $Filme --script res://tests/FieldTour.gd
if ($LASTEXITCODE -ne 0) { throw "Erro na gravação" }
```

### Vídeo da interface 1.2.1

`tests/InterfaceTour.gd` carrega a abertura com o tema “Chave de casa”, move Lucas até o carro com os controles reais, acende a lanterna e examina o envelope. A partir daí a câmera fica pausada. O vídeo usa o último quadro da estrada como fundo da interface e dois cortes escuros para passar ao estágio do portão e depois ao térreo. A demonstração usa os controles do jogo para seguir uma fita, colocar os dois alfinetes, virar as páginas e ampliar a leitura. Os saltos existem somente na demonstração, em perfil de ensaio. O [vídeo da versão 1.2.1](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/Gameplay-1.2.1.mp4) inclui áudio ambiente e efeitos. A gravação usa 1280 × 720 em uma cópia para captura, com 634 quadros a 24 quadros por segundo, H.264 e som estéreo AAC a 48 kHz. O projeto distribuído permanece em 1920 × 1080.

```powershell
$Filme = Join-Path $env:TEMP "Visita-Santa-Monica.avi"
& $Godot --path . --rendering-driver vulkan --disable-vsync --fixed-fps 24 --write-movie $Filme --script res://tests/InterfaceTour.gd
if ($LASTEXITCODE -ne 0) { throw "Erro na gravação" }
```

### Vídeo de referência da edição 1.1

O vídeo anterior de 28,58 s foi capturado em duas tomadas no Godot. A primeira mostra a chegada e o envelope. A segunda começa com a alameda energizada e a chave já recuperada. A gravação usa movimento e colisão do jogo, com comandos roteirizados de `tests/Walkthrough.gd`. O único corte entre os dois locais omite a investigação externa. O clipe foi gerado antes dos últimos ajustes de mapa e álbum. A entrega usa 960 × 540, 24 quadros por segundo, H.264 e som estéreo AAC.
