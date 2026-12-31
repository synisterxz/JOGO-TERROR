# Como verificar o Ato I

## Resultados da edição 1.4.0

Use o Godot 4.8 estável, edição Standard, revisão 6b1d9928d. O roteiro a pé percorre a estrada, o sítio e o térreo. Os encontros continuam ativos. Uma queda pode aumentar a distância e o tempo. Os ensaios cobrem os atalhos, os perfis das versões 1.1 e 1.3.0, os dois idiomas e as ameaças da casa e do sítio.

| Teste | O que confere | Resultado |
|---|---|---|
| Night | Tiros, recarga, desvio, colisão, abrigo, música, pausa, queda e recuperação. Dezesseis aproximações testadas por luz | 140 verificações, 43 refúgios acessíveis e 30 postes novos alinhados ao terreno |
| ShadowRoute | Aparições da estrada e da escada, defesa sem munição, retorno ao quintal, bilhete no estojo, gravação e retomada | 42 verificações, inclusive um perfil gerado com a versão 1.3.0 |
| Wake | O Vigia ataca na saída do escritório. O teste recalcula o percurso no hall, alcança o corredor e pega o documento | Uma queda, uma retomada e progresso preservado |
| NoisyRoute | Percorre a história usando todas as alternativas. Soltar X e apagar a lanterna impedem o avanço indevido | 15 mecanismos forçados, quatro negativos e 61 interações até o encerramento |
| Forest | Medição da base de cada instância sobre os triângulos do terreno, colisão do tronco e conexão entre casca e folhas | 2.362 árvores, 28 na alameda, 26.644 plantas baixas e 148 recortes das copas |
| Supports | Duas patas por ave contra a malha em cena, terminais dos cabos, lona, couro e teias | 40 contatos, diferença máxima de 11,46 mm e 31 superfícies verificadas |
| Crossings | Entrar, soltar o ferrolho, sair, salvar dos dois lados e entrar de novo | 100 verificações, apenas uma batida de porta |
| Fieldwork | Arrastar peças, desfazer, cancelar, remontar o guincho, girar a manivela, operar instrumentos e jogar pelo teclado | 57 verificações sem janela e 71 em Vulkan |
| Finds | Recompensas únicas, largura das pistas nos dois idiomas, atalhos, mapa, trilha, paginação, peças instaladas e fichas | 347 verificações sem janela e 418 em Vulkan, 46 itens |
| Mechanisms | Mecanismos, alternância de idioma, resolver, gravar e reconstruir | 30 mecanismos e 14 rolos opcionais, sem falhas |
| Reach | Volumes que o RayCast3D alcança em pontos livres | 71 de 71 |
| Systems | Portão, galpão, portas da frente, do patamar, dos fundos e do porão, pilhas, agachamento, aves e tempestade | 39 verificações, trovão aos 60 passos físicos para 343 m |
| SaveGame | Retomar posições e objetos, pilhas, painel incompleto, tempos, destino marcado e recuperação de um arquivo danificado | 59 verificações em perfil separado, incluindo os cartões da mesa e o fio do painel |
| LegacySave | Abrir um ponto de retomada gerado pelo projeto 1.1 e conferir os 27 registros, a fita, a pilha, os cartões e os oito versos | 30 verificações, incluindo atualizar e reabrir com um alfinete no térreo e um verso já lido |
| ActI | Interação, tempestade, áudio, entrada, gerador, clímax e conclusão. Salta os trechos entre pontos de interesse | 61 interações e encerramento correto |
| Traversal | Executa a mesma sequência a pé, com colisão, dirigindo o personagem pela entrada normal | 2.940 m sem queda e 2.941 m com uma queda, 61 interações, 13 corvos contabilizados no evento e 30 passos físicos da presença no vidro |
| Menu | Ponteiro, botões, janela 4:3, retrato, tela larga, início da partida e pausa | 94 verificações em Vulkan |
| Tapes | Recortar, inverter, comparar a montagem por amostra e reproduzir | 392 verificações em Vulkan, 5.476.800 amostras compatíveis |
| Photos | Quatro fotografias, rotação, troca, faixas, zoom e evidência recebida | 158 verificações sem janela e 184 em Vulkan |
| Notebook | Abrir evidências e mapa a partir da bancada, voltar com B, navegar pelas 14 fitas e resolver | 297 verificações em Vulkan |
| Folio | Filtros, versos, ampliação, marcadores, trilhas, portão, planta e enquadramento após o zoom | 1.289 verificações em Vulkan, inclusive 320 composições de texto |
| Panels | Botões, foco, valores e arraste, inventário e instrumentos em dois idiomas | 301 verificações em Vulkan |
| Printed | Envelope, livros, desenho, cartões, posições e fio vermelho vistos na cena jogável | 18 verificações sem janela |
| Caderno | Volume da música, silêncio, alfinetes nas duas folhas, leitura em sequência, documentos e dados inválidos | 60 verificações sem janela e 70 em Vulkan |
| Retorno | Iniciar, consultar a planta e a carta, cancelar e confirmar a volta ao menu, conferir o fundo e sair | 22 verificações em Vulkan |

O arquivo sintético `tests/fixtures/ato-i-1.1.json` foi escrito por `ActState.commit()` a partir do pacote anterior, com 41min42s no contador de ensaio e uma troca de cartões feita. O teste coloca uma cópia em um perfil temporário e verifica que apenas abrir o arquivo mantém todos os bytes intactos.

`tests/fixtures/ato-i-1.3.0.json` foi escrito pelo código da tag 1.3.0. Esse perfil está no térreo com o relógio parcialmente montado, uma carta lida, um alfinete e a lanterna a 61,5%. O teste primeiro confirma que carregar mantém o arquivo original. Depois coleta a pistola, atira, guarda, grava novamente e confere a munição, as pistas e o conteúdo do estojo ao retomar.

Os números da interface acima incluem capturas e eventos do ponteiro. Rodar sem janela ou omitir o diretório de capturas reduz a quantidade de verificações. Menu e Retorno requerem uma janela e Vulkan.

## Executar as verificações no projeto

Abra PowerShell na pasta do `project.godot` e informe a localização do Godot 4.8 instalado. Para conferir o projeto sem janela, use os comandos abaixo.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
& $Godot --headless --path . --import
if ($LASTEXITCODE -ne 0) { throw "Erro de importação" }
$Testes = "Forest","Supports","Finds","Fieldwork","Crossings","Mechanisms","Reach","Systems","SaveGame","LegacySave","ActI","Tapes","Photos","Notebook","Folio","Panels","Caderno","Printed","Night","ShadowRoute","NoisyRoute","Wake","Traversal","Walkthrough","InterfaceTour","FieldTour","NightTour"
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

O executável de Windows 1.4.0.0 usa o perfil Release x86-64 e o PCK embutido do Godot 4.8. `tools/verify_release.py` conferiu a integridade das 1.365 entradas, a presença de todas as cenas, scripts, shaders, importações e malhas distribuídas, além dos dados do caderno. O teste cobre 24 cenas, 51 scripts de jogo, 13 shaders, cinco fontes e 86 arquivos de áudio. Os testes e os originais de produção ficam no projeto.

Para repetir a conferência sem abrir o jogo, execute `python tools/verify_release.py .\build\Ecos.exe` na raiz do repositório. Use o executável extraído e a revisão correspondente do projeto. O script espera o executável original sem assinatura. Modificar o projeto e exportar novamente pode alterar os bytes gerados.

No PowerShell, a partir da pasta do executável, rode o diagnóstico opcional e confira as imagens no perfil local. A opção `--pictures` grava novamente os arquivos `ato-i-*.png` do diagnóstico. A partida e as preferências permanecem intactas.

```powershell
$Jogo = Start-Process -FilePath .\Ecos.exe -ArgumentList "--","--verify-act1","--pictures" -PassThru -Wait
$Jogo.ExitCode
$Perfil = Join-Path $env:APPDATA "Godot\app_userdata\Echoes of Santa Mônica"
Get-ChildItem -Path $Perfil -Filter "ato-i-*.png"
```

O diagnóstico aciona o menu, as folhas externas e internas do mapa, as duas faces dos documentos, os itens guardados, o guincho, a coleta da pistola, o bilhete, a revelação de uma foto e as duas criaturas. O registro do disparo precisa indicar seis cartuchos no carregador e a queda do Vigia. O teste falha se a arma não responder, se a fotografia não receber luz ou se faltar um dos dois ciclos da trilha.

O diagnóstico do executável terminou com código 0. As 19 capturas em 1920 × 1080 são distintas. A partida e as preferências do perfil de teste permaneceram idênticas. O Wine registrou limitações em `CreateDispatcherQueueController` e na leitura do nível de branco SDR. O menu e as cenas em 3D renderizaram em Forward+ com Vulkan.

### Atualização local e entrega

O jogo, a atualização e a gravação têm [resumos SHA-256 publicados](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.4.0/SHA256.txt). Para comparar o valor de um pacote no PowerShell, use `Get-FileHash .\Ecos-Windows-x64.zip -Algorithm SHA256`.

O `Ecos-1.4.0\Ecos.exe` distribuído tem 254.467.200 bytes. Seu SHA-256 é `84257550783dd874d059651e3ea4c81444c0ebc37360d9c5e48b11503ca63b78`. O atualizador produziu esses mesmos bytes para 11 entradas de seis versões, entre executáveis, pacotes únicos e volumes .001. Também recusou três entradas inválidas e preservou os arquivos existentes em três conflitos. Conferimos a seleção de `Ecos.zip.001` pela janela do atualizador e a integridade dos dois ZIPs com 7-Zip. Veja [como gerar e testar a atualização](../tools/update/README.md).

O ambiente de teste usa Linux com Wine e renderização Vulkan por software. Os resultados não estimam o desempenho em uma placa de vídeo física. O uso de `--audio-driver Dummy` permite conferir os dados, buses, ciclos e respostas do jogo sem depender de um dispositivo de som.

## Duração e roteiro de teste humano

O roteiro `Traversal.gd` percorre o mapa com colisão. Ele conhece as respostas e não para para ler ou ouvir. Antes do atalho da guarita, a primeira visita ocorria por volta de 18min13s nesse roteiro. Na edição 1.4.0, a entrada aconteceu com **1min12s e 157 m percorridos**. O tempo da investigação externa passou para depois do bilhete de Helena. O percurso inclui paradas opcionais. Estes tempos medem apenas o teste automatizado. Uma segunda passagem com queda no escritório e retorno pelo hall terminou em 21min15s.

| Evento | Relógio do jogo | Caminho acumulado |
|---|---:|---:|
| Entrar na casa | 01min12s | 157 m |
| Sair para buscar as peças | 01min25s | 173 m |
| Voltar à casa depois do poço | 19min44s | 2.797 m |
| Encerrar o ato | 21min12s | 2.940 m |

Para medir uma primeira partida, entregue a uma pessoa que desconhece os enigmas apenas o jogo e o guia de controles. Peça que explore como preferir. Observe em que locais a pessoa volta por ter perdido a orientação e em quais para para ler, escutar ou pensar. Na tela final, anote o tempo de cada trecho, o total e as fitas restauradas. Registre separadamente pausas fora do jogo, número de consultas às dicas e erros de interação. Repita com jogadores diferentes antes de anunciar uma duração típica.

A pausa comum congela o relógio. O caderno conta leitura e ajustes por até dois minutos sem entrada. As cenas do ato e o deslocamento no mundo contam normalmente. A exploração após o encerramento preserva os tempos finais.

## Vídeo de sobrevivência da edição 1.4.0

[Ver a captura de gameplay](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.4.0/Gameplay-1.4.0.mp4). `tests/NightTour.gd` usa os controles do jogo em quatro tomadas com deslocamentos cortados e encontros programados. O roteiro passa pelos postes antes de ligar o gerador, recolhe a arma, quebra a máscara do Vigia, escapa do Farejador pela luz e repõe a bala gasta. O vídeo foi renderizado em 1280 × 720, 20 quadros por segundo, com áudio estéreo a 48 kHz. A gravação usa uma cópia do projeto com o tamanho do viewport ajustado para 1280 × 720 e modo janela. O jogo distribuído preserva a resolução original.

```powershell
$Filme = Join-Path $env:TEMP "Santa-Monica-Lastro.avi"
& $Godot --path . --windowed --resolution 1280x720 --rendering-driver vulkan --disable-vsync --fixed-fps 20 --write-movie $Filme --script res://tests/NightTour.gd
if ($LASTEXITCODE -ne 0) { throw "Erro na gravação" }
```

### Vídeo do percurso e das bancadas em 1.3.0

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
