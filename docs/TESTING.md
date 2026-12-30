# Como verificar o Ato I

## Resultados da edição 1.2.1

Use o Godot 4.8 estável, edição Standard, revisão 6b1d9928d. O roteiro a pé percorre a estrada, o sítio e o térreo. Testes específicos cobrem também a música da abertura, os alfinetes, os dois idiomas e a retomada de uma partida iniciada na versão 1.1.

| Teste | O que confere | Resultado |
|---|---|---|
| Mechanisms | Mecanismos, alternância de idioma, resolver, gravar e reconstruir | 26 desafios da história e 14 rolos, sem falhas |
| Reach | Volumes que o RayCast3D alcança em pontos livres | 64 de 64 |
| Systems | Portão, galpão, portas da frente, do patamar, dos fundos e do porão, pilhas, agachamento, aves e tempestade | 39 verificações, trovão aos 60 passos físicos para 343 m |
| SaveGame | Retomar posições e objetos, pilhas, painel incompleto, tempos, fita marcada e recuperação de um arquivo danificado | 55 verificações em perfil separado, incluindo os cartões da mesa e o fio do painel |
| LegacySave | Abrir um ponto de retomada gerado pelo projeto 1.1 e conferir os 27 registros, a fita, a pilha, os cartões e os oito versos | 30 verificações, incluindo atualizar e reabrir com um alfinete no térreo e um verso já lido |
| ActI | Interação, tempestade, áudio, entrada, gerador, clímax e conclusão. Salta os trechos entre pontos de interesse | 60 interações e encerramento correto |
| Traversal | Executa a mesma sequência a pé, com colisão, dirigindo o personagem pela entrada normal | 2.753 m, 60 interações, 13 corvos contabilizados no evento e 30 passos físicos da presença no vidro |
| Menu | Ponteiro, botões, janela 4:3, retrato, tela larga, início da partida e pausa | 93 verificações em Vulkan |
| Tapes | Recortar, inverter, comparar a montagem por amostra e reproduzir | 392 verificações em Vulkan, 5.476.800 amostras compatíveis |
| Photos | Quatro fotografias, rotação, troca, faixas, zoom e evidência recebida | 184 verificações em Vulkan |
| Notebook | Abrir evidências e mapa a partir da bancada, voltar com B, navegar pelas 14 fitas e resolver | 273 verificações em Vulkan |
| Folio | Filtros, versos, ampliação, marcadores, trilhas, portão, planta e enquadramento após o zoom | 1.274 verificações em Vulkan, inclusive 316 composições de texto |
| Panels | Botões, foco, valores e arraste, inventário e instrumentos em dois idiomas | 301 verificações em Vulkan |
| Printed | Envelope, livros, desenho, cartões, posições e fio vermelho vistos na cena jogável | 27 verificações com 8 capturas em Vulkan |
| Caderno | Volume da música, silêncio, alfinetes nas duas folhas, leitura em sequência, documentos e dados inválidos | 60 sem janela e 70 em cada execução Vulkan a 1600 × 900 e 1024 × 768 |
| Retorno | Iniciar, consultar a planta e a carta, cancelar e confirmar a volta ao menu, conferir o fundo e sair | 20 verificações em Vulkan |

O arquivo sintético `tests/fixtures/ato-i-1.1.json` foi escrito por `ActState.commit()` a partir do pacote anterior, com 41min42s no contador de ensaio e uma troca de cartões feita. O teste coloca uma cópia em um perfil temporário e verifica que apenas abrir o arquivo mantém todos os bytes intactos.

Os números da interface acima incluem capturas e eventos do ponteiro. Rodar sem janela ou omitir o diretório de capturas reduz a quantidade de verificações. O teste de menu requer uma janela e Vulkan.

## Executar as verificações no projeto

Abra PowerShell na pasta do `project.godot` e informe a localização do Godot 4.8 instalado. Para conferir o projeto sem janela, use os comandos abaixo.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
& $Godot --headless --path . --import
if ($LASTEXITCODE -ne 0) { throw "Erro de importação" }
$Testes = "Mechanisms","Reach","Systems","SaveGame","LegacySave","ActI","Tapes","Photos","Notebook","Folio","Panels","Caderno","Printed","Traversal"
foreach ($Teste in $Testes) {
    & $Godot --headless --path . --fixed-fps 60 --script "res://tests/$Teste.gd"
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para conferir os desenhos e as ações do mouse, use os testes com janela. `--audio-driver Dummy` permite executá-los sem saída de áudio.

```powershell
$Fotos = Join-Path $env:TEMP "Ecos-Ato-I-capturas"
New-Item -ItemType Directory -Path $Fotos -Force | Out-Null
foreach ($Teste in "Menu","Photos","Tapes","Notebook","Folio","Panels","Caderno","Printed","Retorno") {
    & $Godot --path . --rendering-driver vulkan --audio-driver Dummy --disable-vsync --fixed-fps 60 --script "res://tests/$Teste.gd" -- $Fotos
    if ($LASTEXITCODE -ne 0) { throw "Falha em $Teste" }
}
```

Para o caminho automático na velocidade do relógio, faça uma passagem separada.

```powershell
& $Godot --headless --path . --max-fps 60 --script res://tests/Traversal.gd
```

## Executável de Windows

O executável entregue foi gerado em modo Release x86-64, versão 1.2.1.0, com o pacote de dados embutido. O registro de exportação confirma as 19 cenas, 39 scripts de jogo, 10 shaders, 618 recursos binários, 60 materiais e todos os 75 arquivos de áudio. As duas artes de chegada e as três fontes da v1 conferem com os [resumos originais](PORT.md). A verificação do menu e da entrada no mundo foi feita no próprio executável via Wine e Vulkan com llvmpipe. A arte e o retângulo do menu mediram 1920 × 1080. A diferença entre a maior e a menor luminância na amostragem da região da imagem foi 0,917. O teste rejeita fundo plano. A estrada carregou 2.795 árvores, 64 alvos, 60 sons e 14 rolos. O diagnóstico também confirma o tema de 58 segundos no canal Music, um alfinete por folha e o progresso de seis para cinco versos por ler.

No PowerShell, a partir da pasta do executável, rode o diagnóstico opcional e confira as imagens no perfil local. A opção `--pictures` grava novamente os arquivos `ato-i-*.png` do diagnóstico. A partida e as preferências permanecem intactas.

```powershell
$Jogo = Start-Process -FilePath .\Ecos.exe -ArgumentList "--","--verify-act1","--pictures" -PassThru -Wait
$Jogo.ExitCode
$Perfil = Join-Path $env:APPDATA "Godot\app_userdata\Echoes of Santa Mônica"
Get-ChildItem -Path $Perfil -Filter "ato-i-*.png"
```

O diagnóstico produziu onze imagens de 1920 × 1080 e terminou com código 0. As capturas mostram o menu, a estrada, o mapa antes e depois do alfinete, o envelope nos dois lados, a planta, a carta de Helena, o leitor ampliado, o arquivo de cartas e o próximo verso por ler. O programa também passou no modo sem janela. Iniciar normalmente abre o jogo sem executar a verificação.

### Atualização local e entrega

Os arquivos em [windows-v1.2.1](https://github.com/synisterxz/JOGO-TERROR/tree/windows-v1.2.1) foram baixados sem autenticação e comparados com as cópias locais. O ZIP de Windows tem 145.630.780 bytes e fica no Git LFS. Use o [download direto](https://media.githubusercontent.com/media/synisterxz/JOGO-TERROR/windows-v1.2.1/Ecos-Windows-x64.zip) para receber o pacote completo.

Os dois ZIPs da edição passaram nos testes do 7-Zip e da biblioteca `zipfile`. O SHA-256 do arquivo `Ecos-1.2.1\Ecos.exe` extraído é `b31ee7256ae2aca3940aba79f29c7dcb4d4b1be06ab20916d677f725acac3aaf`. O SHA-256 de cada pacote está em [SHA256.txt](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/SHA256.txt).

O atualizador foi executado no Wine com nove entradas válidas. Para cada edição original de quatro partes, foram testados o executável e o primeiro volume. Para o Ato I 1.1, foram testados o executável, o ZIP e os volumes. Para o Ato I 1.2, foram testados o ZIP e os volumes. Todos produziram o mesmo executável de 237.286.064 bytes. A janela de seleção também foi exercitada com `Ecos.zip.001` na presença das outras três partes. O executável reconstruído foi iniciado a partir de duas bases diferentes.

O programa recusou dois conjuntos incompletos e um executável incompatível. O destino já ocupado permaneceu intacto. As origens mantiveram seus resumos SHA-256. Veja [como gerar e testar a atualização](../tools/update/README.md).

O Wine registrou suporte incompleto a `CreateDispatcherQueueController` e à leitura do branco SDR. O jogo concluiu todas as verificações. Os testes com renderização por software não medem o desempenho em uma placa de vídeo física. A validação em Windows nativo permanece pendente.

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

## Vídeo da interface 1.2.1

`tests/InterfaceTour.gd` carrega a abertura com o tema “Chave de casa”, move Lucas até o carro com os controles reais, acende a lanterna e examina o envelope. A partir daí a câmera fica pausada. O vídeo usa o último quadro da estrada como fundo da interface e dois cortes escuros para passar ao estágio do portão e depois ao térreo. A demonstração usa os controles do jogo para seguir uma fita, colocar os dois alfinetes, virar as páginas e ampliar a leitura. Os saltos existem somente na demonstração, em perfil de ensaio. O [vídeo da versão 1.2.1](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/Gameplay-1.2.1.mp4) inclui áudio ambiente e efeitos. A gravação usa 1280 × 720 em uma cópia para captura, com 634 quadros a 24 quadros por segundo, H.264 e som estéreo AAC a 48 kHz. O projeto distribuído permanece em 1920 × 1080.

```powershell
$Filme = Join-Path $env:TEMP "Visita-Santa-Monica.avi"
& $Godot --path . --rendering-driver vulkan --disable-vsync --fixed-fps 24 --write-movie $Filme --script res://tests/InterfaceTour.gd
if ($LASTEXITCODE -ne 0) { throw "Erro na gravação" }
```

### Vídeo de referência da edição 1.1

O vídeo anterior de 28,58 s foi capturado em duas tomadas no Godot. A primeira mostra a chegada e o envelope. A segunda começa com a alameda energizada e a chave já recuperada. A gravação usa movimento e colisão do jogo, com comandos roteirizados de `tests/Walkthrough.gd`. O único corte entre os dois locais omite a investigação externa. O clipe foi gerado antes dos últimos ajustes de mapa e álbum. A entrega usa 960 × 540, 24 quadros por segundo, H.264 e som estéreo AAC.
