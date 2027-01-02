# Como verificar o Ato I

## O Ferrolho 1.6.0

Para testar a partida completa com colisão, use **ManorRun** para as peças dentro da casa e **Traversal** para a busca clássica no sítio. Os dois roteiros usam os controles de movimento do jogador e o raio de interação real. O bot já conhece os caminhos e as soluções. O tempo registrado serve para reproduzir a partida, sem estimar quanto tempo uma pessoa levaria para explorar.

Em uma importação limpa da 1.6.0, os dois roteiros alcançaram os créditos a pé. A primeira entrada ocorreu aos 1min12s, após 157 m, nos dois casos.

| Rota | Volta ao exterior | Segunda entrada | Créditos | Caminho | Interações |
|---|---|---|---|---:|---:|
| Casa e poço | 3min35s | 4min31s | 5min59s | 625 m | 43 |
| Sítio e capela | 1min25s | 19min45s | 21min13s | 2.941 m | 61 |

O projeto de teste, montado sem a pasta de importação nem configurações de usuário, passou na inicialização e nos 41 roteiros listados abaixo. Não houve regravação de arquivos versionados pelo Godot. Executamos separadamente os 13 roteiros com janela em Vulkan. Eles cobriram 3.424 verificações, incluindo a leitura de 348 documentos em português e inglês, os cliques em itens de páginas diferentes e a saída pelo menu. Os contadores incluem as verificações de captura de imagem.

| Teste | Cobertura |
|---|---|
| ManorRun | Estrada, soleira, duas escadas, os dois segredos, a perseguição, o jardim, o poço, a volta à casa, o espelho e os créditos em 43 interações |
| HouseRoute | 13 interações a pé entre os andares, inclusive portas de retorno e grade de serviço. Compara a rota pelo hall com o atalho |
| ManorSave | 105 verificações de passagens abertas, posição, alfinetes por andar, itens, chave da reserva e recuperação de um ponto dentro da nova estante |
| Ferrolho | 56 verificações de ruído, luz, máscara, impactos, recuperação, combate, perseguição pelas duas escadas e abrigo |
| ManorTour | Lanterna, estante, clarão, retorno do inimigo, pistola e saída lateral do arquivo em uma tomada |
| EntryView | 6.465 pontos da malha caminhável com três alturas de câmera. Compara a visibilidade do exterior com raios de colisão para nove pontos da porta |
| RenderIntegrity | 144 trechos do terreno, 51 da cerca, níveis dos cinco modelos de árvore, integridade das malhas de sombra, planos de reflexão e volumes opacos |
| AtlasWings | Mudança automática de piso, planta antes e depois de descobrir os segredos, marcas e textos em português e inglês |
| Panels | Botões e controles de volume, itens em páginas diferentes, clique na chave do galpão, leitura da anotação e volta aos pertences |
| Finds | Todos os 51 itens distribuídos em cinco páginas, seleção, uso e retorno por teclado |
| Systems | 48 verificações incluindo o temporizador do trovão, lanterna, corvos, colisões e troca de detalhe nas quatro câmeras |

Consulte [renderização e comparação de imagens](RENDER.md) para repetir as medições em Vulkan. O teste adicional `RenderCensus` requer uma janela e uma pasta de saída. O modo sem janela serve para as verificações de geometria e jogabilidade.

## Resultados de Linha Morta 1.5.0

Use o **Godot 4.8 Standard**, revisão `6b1d9928d`. A chamada no hall é opcional. Há testes separados para ignorar o telefone, atender e se esconder, enfrentar a Escuta, ser derrubado e voltar pelo hall. Os testes de partida usam dados de ensaio.

| Teste | O que foi verificado | Resultado |
|---|---|---|
| Line | Gancho, pausa, chamadas, lanterna, tiro, trajetória da moeda e perseguição pelas três criaturas | 51 verificações, quatro arremessos |
| LineDanger | Três golpes sem alterar a saúde por código, retomada no hall, nova tentativa, corrida e saída pela porta | 53 verificações |
| LineTour | Atender, agachar, mirar, arremessar e ver a Escuta seguir o som até o corredor | Fuga sem arma e sem ferimentos |
| LineSave | Perfil 1.4.0, desligar no meio da fala, voltar à casa, escapar e carregar a segunda chamada | 42 verificações |
| LineBook | Ficha da moeda, teclas L, F e V, áudio, legendas em português e inglês e acesso limitado às falas já ouvidas | 44 verificações sem janela e 49 com Vulkan |
| AudioLoad | Três bancos de som, 48 trocas de ambiente, 24 pausas, retomada e encerramento | 307 verificações, 19.200 efeitos, até 32 fontes de cada vez |
| Finds | Pistas, mapa, quatro páginas de pertences, peças instaladas, leitura e seleção | 47 itens, 353 verificações sem janela e 425 com Vulkan |
| Menu e Retorno | Arte horizontal e vertical, entrada no jogo, pausa, retorno ao título e saída | 94 e 22 verificações com Vulkan |

`tests/fixtures/ato-i-1.4.0.json` foi gravado pelo código da edição anterior. O arquivo contém uma partida de teste no térreo. `LineSave` confere a restauração da munição e a presença de uma única moeda depois de várias tentativas. O telefone é registrado separadamente dos 71 alvos fixos do mapa e só fica ativo dentro da casa.

Durante o teste acelerado, um processo do Godot parou no mixer de áudio. A edição atual sincroniza os parâmetros dos efeitos com o driver a cada quadro, inclusive em pausa. `AudioLoad` é um teste de regressão dessa situação. Para detalhes sobre o processamento, veja [Áudio](AUDIO.md).

Na cópia sem diretório `.godot`, a importação, a inicialização e os 33 testes terminaram com código 0. O editor não reescreveu os arquivos de origem. A travessia com encontros ativos percorreu 2.940 m e completou 61 interações. O Jolt registrou uma espera por espaço na fila de física durante esse ensaio acelerado. O percurso terminou sem falhas.

O teste da vegetação confirmou 2.362 árvores, 26.644 plantas baixas e 148 recortes de copas. Os 43 refúgios foram alcançados. O teste das aves mediu o suporte de 40 patas, com desvio máximo de 11,46 mm. O catálogo de itens conserva os 14 achados de campo. A moeda é um pertence opcional, separado dessa contagem.

## Histórico da edição 1.4.0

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
$Testes = "Forest","Supports","Finds","Fieldwork","Crossings","Mechanisms","Reach","Systems","SaveGame","LegacySave","ActI","Tapes","Photos","Notebook","Folio","Panels","Caderno","Printed","Night","ShadowRoute","NoisyRoute","Wake","Traversal","Walkthrough","InterfaceTour","FieldTour","NightTour","Line","LineDanger","LineSave","LineBook","LineTour","AudioLoad","HouseRoute","ManorRun","ManorSave","ManorTour","Ferrolho","EntryView","RenderIntegrity","AtlasWings"
foreach ($Teste in $Testes) {
    & $Godot --headless --path . --fixed-fps 60 --script "res://tests/$Teste.gd"
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para conferir os desenhos e as ações do mouse, use os testes com janela. `--audio-driver Dummy` permite executá-los sem saída de áudio.

```powershell
$Fotos = Join-Path $env:TEMP "Ecos-Ato-I-capturas"
New-Item -ItemType Directory -Path $Fotos -Force | Out-Null
foreach ($Teste in "Menu","Finds","Fieldwork","Photos","Tapes","Notebook","Folio","Panels","Caderno","Printed","LineBook","AtlasWings","Retorno") {
    & $Godot --path . --rendering-driver vulkan --audio-driver Dummy --disable-vsync --fixed-fps 60 --script "res://tests/$Teste.gd" -- $Fotos
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para o caminho automático na velocidade do relógio, faça uma passagem separada.

```powershell
& $Godot --headless --path . --max-fps 60 --script res://tests/Traversal.gd
```

## Executável de Windows

O executável do Windows 1.6.0.0 usa o perfil Release x86-64 e incorpora o pacote PCK do Godot 4.8. `tools/verify_release.py` inspeciona a posição e o conteúdo do pacote, as cenas compiladas, scripts, shaders, malhas, importações dos três GLBs, fontes e arquivos de áudio. O ZIP do projeto também inclui os geradores, as gravações de origem e os testes.

Para repetir a conferência sem abrir o jogo, execute `python tools/verify_release.py .\build\Ecos.exe` na raiz do repositório. Use o executável extraído e a revisão correspondente do projeto. O script espera o executável original sem assinatura. Modificar o projeto e exportar novamente pode alterar os bytes gerados.

No PowerShell, a partir da pasta do executável, rode o diagnóstico opcional e confira as imagens no perfil local. A opção `--pictures` grava novamente os arquivos `ato-i-*.png` do diagnóstico. A partida e as preferências permanecem intactas.

```powershell
$Jogo = Start-Process -FilePath .\Ecos.exe -ArgumentList "--","--verify-act1","--pictures" -PassThru -Wait
$Jogo.ExitCode
$Perfil = Join-Path $env:APPDATA "Godot\app_userdata\Echoes of Santa Mônica"
Get-ChildItem -Path $Perfil -Filter "ato-i-*.png"
```

O diagnóstico aciona o menu, o mapa, as duas faces dos documentos, a montagem do guincho, a pistola, o bilhete, a revelação de uma foto e as quatro criaturas. A linha `LINE` mostra a detecção do telefone, a entrega da moeda e a reação da Escuta ao primeiro impacto. A linha `NIGHT` deve indicar seis cartuchos no carregador após atingir a máscara do Vigia. O diagnóstico também confere os dois ciclos de música em jogo. A linha `MANOR` confirma a leitura dos três modelos de mão, o alvo do sol, a entrada das duas salas secretas e o atordoamento do Ferrolho com um tiro na máscara.

Com `--pictures`, confira as 27 capturas em 1920 × 1080. As cinco últimas mostram a galeria, o vão da estante, a câmara escura, o jardim de inverno e a perseguição. O diagnóstico usa um perfil de teste. Confira o código de saída 0 e a mensagem `ACT I PASS` antes de considerar o teste bem-sucedido.

### Atualização local e entrega

O jogo, a atualização e a gravação têm [resumos SHA-256 publicados](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.6.0/SHA256.txt). Para comparar o valor de um pacote no PowerShell, use `Get-FileHash .\Ecos-Windows-x64.zip -Algorithm SHA256`.

O atualizador local reconhece oito originais por tamanho e SHA-256. A validação compara o executável reconstruído com o binário exportado para Windows em 12 entradas, incluindo o ZIP de Linha Morta, jogos extraídos e as primeiras partes .001. Também verifica três entradas inválidas e cinco conflitos com uma pasta de destino existente. Veja [como gerar e testar a atualização](../tools/update/README.md).

O ambiente de teste usa Linux com Wine e renderização Vulkan por software. O Wine informou que a fila de eventos do Windows e a consulta do nível de branco SDR estavam indisponíveis. O diagnóstico do jogo chegou a `ACT I PASS` com 27 capturas diferentes, código de saída zero e perfil de usuário inalterado. Os resultados não estimam o desempenho em uma placa de vídeo física. O uso de `--audio-driver Dummy` permite conferir os dados, buses, ciclos e respostas do jogo sem depender de um dispositivo de som.

## Duração e roteiro de teste humano

O roteiro `Traversal.gd` percorre o mapa com colisão. Ele conhece as respostas e avança sem esperar pela leitura ou pela narração. Na edição 1.5.0, Lucas entrou na casa com **1min12s e 157 m percorridos**. A investigação externa acontece depois do bilhete de Helena. O roteiro inclui visitas opcionais e passa pelo hall sem pegar a arma nem atender ao telefone. Estes tempos medem apenas o teste automatizado. As quedas, os desvios e as escolhas de quem joga podem mudar os resultados.

| Evento | Relógio do jogo | Caminho acumulado |
|---|---:|---:|
| Entrar na casa | 01min12s | 157 m |
| Sair para buscar as peças | 01min25s | 173 m |
| Voltar à casa depois do poço | 19min44s | 2.797 m |
| Encerrar o ato | 21min12s | 2.940 m |

Para medir uma primeira partida, entregue a uma pessoa que desconhece os enigmas apenas o jogo e o guia de controles. Peça que explore como preferir. Observe em que locais a pessoa volta por ter perdido a orientação e em quais para para ler, escutar ou pensar. Na tela final, anote o tempo de cada trecho, o total e as fitas restauradas. Registre separadamente pausas fora do jogo, número de consultas às dicas e erros de interação. Repita com jogadores diferentes antes de anunciar uma duração típica.

A pausa comum congela o relógio. O caderno conta leitura e ajustes por até dois minutos sem entrada. As cenas do ato e o deslocamento no mundo contam normalmente. A exploração após o encerramento preserva os tempos finais.

## Vídeo de O Ferrolho 1.6.0

[Ver a fuga do arquivo em uma tomada](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.6.0/Gameplay-1.6.0.mp4). O roteiro começa depois do gramofone, com a arma guardada. Um perfil de teste opera o jogo. A captura no Godot gera 443 quadros a 24 quadros por segundo e 18,46 segundos de áudio estéreo. Ela usa o relógio de gravação do motor. Não é uma medição de desempenho.

Para reproduzir a captura, use uma cópia do projeto com `viewport_width=1280` e `viewport_height=720`, importe e execute em PowerShell.

```powershell
$Filme = Join-Path $env:TEMP "Ecos-Ferrolho.avi"
& $Godot --path . --windowed --resolution 1280x720 --rendering-driver vulkan --disable-vsync --fixed-fps 24 --write-movie $Filme --script res://tests/ManorTour.gd
```

## Vídeo de Linha Morta 1.5.0

[Ver a fuga gravada em jogo](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.5.0/Gameplay-1.5.0.mp4). `tests/LineTour.gd` começa no hall, usa um perfil temporário, move Lucas pelos controles do jogo e acompanha a criatura até o corredor. A cena não tem cortes. O vídeo foi capturado durante o desenvolvimento, antes dos últimos ajustes de distância dos golpes, sincronização de áudio e reprodução pelo caderno. A tomada usa 474 quadros a 20 quadros por segundo, 23,7 s no total, H.264 e AAC estéreo a 48 kHz.

A gravação usa uma cópia do projeto com `viewport_width=1280` e `viewport_height=720`. O executável distribuído mantém 1920 × 1080. Para gerar o vídeo bruto, reserve espaço para o arquivo AVI e execute o comando em uma cópia de trabalho.

```powershell
$Filme = Join-Path $env:TEMP "Linha-Morta.avi"
& $Godot --path . --windowed --resolution 1280x720 --rendering-driver vulkan --disable-vsync --fixed-fps 20 --write-movie $Filme --script res://tests/LineTour.gd
if ($LASTEXITCODE -ne 0) { throw "Erro na gravação" }
```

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
