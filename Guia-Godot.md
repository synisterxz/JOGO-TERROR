# Ecos de Santa Mônica
## Ato I · A Volta para Casa · 1.2.1

Jogo de investigação em primeira pessoa para Windows x86-64. Lucas Mendes, restaurador de áudio de 28 anos, retorna ao sítio vinte anos depois da noite de 14 de novembro de 2006. Uma fita de doze segundos dá início ao percurso. O ato vai da estrada ao térreo. O andar superior e o porão têm estrutura física e acessos trancados.

**Para jogar**, extraia o pacote do Windows e abra `Ecos.exe` em uma pasta nova. O menu **Opções** indica a versão instalada. Quem já tem o jogo pode usar o atualizador local. Consulte [LEIA-ME.md](LEIA-ME.md).

**Para editar**, clone o repositório ou baixe o [projeto completo da versão 1.2.1](https://github.com/synisterxz/JOGO-TERROR/archive/refs/tags/v1.2.1.zip), com `project.godot`, `assets` e `tools/masters`. A distribuição usa o Godot 4.8 estável padrão, GDScript e Forward+ sobre Vulkan. A importação e a execução do jogo dispensam Python. O gerador de áudio é uma ferramenta opcional.

### 1 · Abrir e testar o projeto

1. Extraia o diretório `JOGO-TERROR-1.2.1` inteiro em um caminho novo e gravável. Confira a presença de `project.godot`, `scenes/Exterior.tscn`, `scenes/HouseInterior.tscn` e `assets/act`.
2. No Gerenciador de Projetos do Godot 4.8 Standard, escolha **Importar** e selecione `project.godot`. Espere a primeira importação de imagens, sons, fontes e scripts acabar.
3. Pressione **F5** para abrir o menu. A arte deve mostrar a casa sob chuva. Escolha **Iniciar jogo**. Ao testar novamente, use **Continuar** para retomar ou **Novo jogo** para reiniciar.
4. Para ir direto ao ponto inicial durante a edição, abra `scenes/Exterior.tscn` e pressione **F6**. O controlador lê as entradas e grava pontos de retomada. Os testes em `tests/` usam modo de ensaio ou um diretório de teste separado.
5. Para inspecionar a casa, abra `scenes/HouseInterior.tscn` na vista 3D. Jogue pelo mundo integrado em `Exterior.tscn`. A casa recebe jogador, áudio, tempestade e progressão do nó pai.

#### Onde editar

| Caminho relativo à raiz | Função |
|---|---|
| `project.godot`, `default_bus_layout.tres`, `export_presets.cfg` | Entrada, renderização, física, ações, áudio e exportação |
| `scenes/` | 19 cenas nativas, incluindo a matriz arquitetural da v1, o mundo montado, a casa e as interfaces |
| `scripts/` | Controladores de jogo, atores, inventário, diário, mecanismos, gravação local e opções |
| `shaders/` | Céu, trilha, chuva, partículas, tecido, tela de chegada, água, vidro e VHS |
| `assets/act/` | Malhas, superfícies e dados gerados por conjunto |
| `assets/world/` | Geometria e materiais reaproveitados da propriedade original |
| `assets/materials/` | Albedo, normais, mapas ORM, recortes e mapas auxiliares |
| `assets/art/` | Artes de chegada, álbum, ícone, papel, gravuras e impressão dos objetos |
| `assets/fonts/` | Cinzel, Cormorant Garamond e Manrope em WOFF2. Caveat e Courier Prime em TTF. Cinco licenças OFL |
| `assets/audio/` | Sons e vozes prontos, `reels/index.json`, 14 rolos editáveis e créditos |
| `assets/licenses/` | Licença do Godot e atribuições de terceiros |
| `tools/` | Geradores de terreno, móveis, arquitetura e superfícies. Os originais para `DetailBake.gd` ficam em `tools/masters/` |
| `tests/` | Testes de mecanismos, acesso, percurso, retomada, menus e captura |
| `generate_audio.py` | Geração local do banco de teste com NumPy, SciPy e wave |
| `docs/` | Procedimentos de teste, inventário de áudio, correspondência com a v1 e soluções opcionais |

#### O que mudou no caderno de Lucas

- **Chegada e pausa.** O medalhão da chave, as gravuras, o acabamento dourado e as molduras se repetem no título, nas opções e na ficha de progresso. Nos controles de brilho, volume e sensibilidade, arraste o indicador ou use as setas. O fundo escolhe entre as artes horizontal e vertical da v1.
- **Mapa.** `scripts/Survey.gd` lê as alturas reais e traça as curvas de nível. A busca A* usa as trilhas de `SitePlan` e a passagem do portão. `PocketAtlas.gd` projeta posição, direção e 14 fitas numeradas. A medida em metros no painel é a distância direta. `GroundPlan.gd` mostra o térreo, o cômodo atual, o mobiliário e os acessos bloqueados. Use **M**, a roda do mouse ou **+** e **−**, arraste ou use as setas. **0** ajusta a folha, **C** localiza Lucas e **T** alterna a trilha exterior. **A** e **D** percorrem fitas acessíveis. **X** retoma o objetivo.
- **Alfinetes.** No mapa ou na planta, use o botão direito para marcar, mover ou retirar um ponto da folha. **G** centraliza a marca ou fixa a primeira na posição de Lucas. **Shift + G** renova a marca em Lucas. **Delete** remove a marca. As duas vistas são independentes.
- **Correspondência.** Oito documentos ganharam versos em português e inglês. `CaseFile.gd` conserva os registros principais. `Correspondence.gd` organiza títulos, categorias e versos. `EvidencePage.gd` separa letra cursiva, anotações e datilografia. Use **Tab** e **1** a **4** para ver tudo, cartas, fitas ou fotos. **F** vira o papel, **V** abre o leitor ou amplia a foto. **Esc** fecha primeiro a ampliação. Na aba **Cartas**, a fita vermelha indica versos por ler. **N** ou o contador abre o próximo deles. Na bancada de fita, **F** continua invertendo o trecho.
- **Objetos.** `Keepsakes.gd` e `Instruments.gd` desenham o envelope, as fichas, as fitas e os mecanismos. `PrintedClues.gd` posiciona os impressos em 3D. Ele acompanha a retirada do envelope, a posição de cada cartão e a linha de algodão no mapa da parede. O shader `printed_paper.gdshader` limita a luz direta sobre o papel a curta distância. O alcance das interações continua definido pela cena 3D.
- **Progresso.** O nome do projeto, o local do arquivo salvo e a revisão 3 do formato permanecem os mesmos do Ato I 1.1. A seção opcional `paper` de `ActState.gd` guarda os alfinetes e os versos vistos. Partidas antigas conservam as cartas já recolhidas e começam sem marcas de leitura.

### 2 · Montar Exterior.tscn

A cena já vem montada e pode ser editada diretamente. Para reconstruí-la em outra cópia do projeto, crie um **Node3D** chamado `Exterior`, anexe `res://scripts/Act1Manager.gd` e salve em `res://scenes/Exterior.tscn`. Use **Instanciar cena filha** na ordem abaixo. Todas as instâncias ficam na raiz, sem rotação, com escala unitária. Mantenha os nomes exatos para os caminhos usados em `@onready`.

| Nó filho | Recurso ou tipo | Posição local em metros |
|---|---|---|
| `Atmosphere` | `scenes/Atmosphere.tscn` | (0, 0, 0) |
| `Estate` | `scenes/Homestead.tscn`, renomear a instância para `Estate` | (0, 0, 0) |
| `Landscape` | `scenes/Landscape.tscn` | (0, 0, 0) |
| `Roadside` | `scenes/Roadside.tscn` | (0, 0, 0) |
| `HouseInterior` | `scenes/HouseInterior.tscn` | (0, 1.56, 0) |
| `AudioManager` | Node3D com `scripts/AudioManager.gd` | (0, 0, 0) |
| `Player` | `scenes/Player.tscn` | (3.21, 0.021, 139.56) |
| `Storm` | `scenes/Storm.tscn` | (0, 0, 0) |
| `Perches` | `scenes/Perches.tscn` | (0, 0, 0) |
| `Puddles` | `scenes/Puddles.tscn` | (0, 0, 0) |
| `WeatherFX` | `scenes/WeatherFX.tscn` | (0, 0, 0) |
| `HUD` | `scenes/HUD.tscn`, CanvasLayer | Camada 8 |

1. **Terreno.** Considere 1 unidade igual a 1 metro e norte na direção −Z. A soleira é a origem horizontal. `scripts/SitePlan.gd` define os pontos de interesse, o traçado usado pelo mapa e o limite de 150 m em cada sentido. A área nominal é de 300 × 300 m, com uma faixa de terreno além da borda para cobrir o horizonte. A malha, as alturas de colisão e o posicionamento das árvores usam o mesmo relevo.
2. **Propriedade.** `tools/Homestead.gd` deriva a fachada, a varanda, o galpão, o poço e o portão de `scenes/Estate.tscn`. Guarde essa matriz para poder gerar de novo. No mundo jogável, instancie somente `Homestead.tscn` para esse conjunto. `Roadside` acrescenta o carro, a árvore caída, a guarita, pontos de pesquisa, relés e gerador. Pontos úteis no plano X/Z são o carro (6.4, 136), a guarita (−10, 80), o portão (−2.184, 63), o galpão (81, 7), o gerador (87, 10), o poço (−22, 43) e a porta (0, 0).
3. **Jogador.** Em `Player.tscn`, mantenha `CharacterBody3D` na camada física 2, máscara 1, cápsula de 1,78 m, pivô `CameraJuice` em Y = 1,646 m, câmera com FOV de 67° e `AudioListener3D` ativo. O `RayCast3D` chamado `InteractionSystem` aponta a (0, 0, −3.25), com máscara 5 e detecção de áreas. Os volumes de uso ficam na camada física 3, valor 4. O alcance padrão de interação é 2,45 m. O raio também considera as paredes.
4. **Temporal.** `StormController.gd` liga céu, relâmpagos, vidros e luzes. O trovão chega depois de distância / 343 segundos. Os corvos são instâncias de `Crow.tscn` em `Perches`. A proximidade e a luz sem obstáculo alertam o bando. `WeatherFX.tscn` contém sete sistemas GPUParticles3D para chuva, respingos, bruma, poeira, memórias, papel e goteiras.
5. **Água.** `Puddles.tscn` usa duas câmeras de reflexão, uma para o solo e outra para a varanda. `scripts/Puddles.gd` coloca as poças nas cotas 0,014 m e 1,572 m. Os SubViewports compartilham o cenário, refletem a câmera e renderizam a máscara 8. A água fica fora da própria reflexão. O shader `rain_puddle.gdshader` recebe os impactos dos passos.
6. **Interface.** `MainMenu.tscn` e `HUD.tscn` instanciam `Arrival.tscn` com as artes da v1. `Backdrop.gd` reaplica as âncoras de tela inteira ao iniciar e escolhe a imagem pela proporção da janela. `Letterpress.gd` carrega as três fontes locais. O jogo inicia em português em um perfil limpo.
7. **Teste.** Com F6, mire no envelope do porta-malas. Depois de ler com E, abra o mapa com M. Feche com Esc. A trilha sonora ambiente deve voltar e o controle da câmera deve ser recuperado.

### 3 · Montar o térreo e conferir as ligações

O gerador `tools/HouseInterior.gd` chama, em ordem, `props()`, `build_shell()`, `hall()`, `living()`, `dining()`, `kitchen()`, `bathroom()`, `study()`, `service()` e `reflections()`. Cada chamada cria as malhas e os volumes correspondentes. A raiz usa `scripts/GroundFloor.gd`. O piso interno local é Y = 0. Some 1,56 m somente na instância em `Exterior`.

1. **Casca e circulação.** A casa mede aproximadamente 13,6 × 17 m por dentro. As paredes longitudinais ficam em X = ±2,2 m e as externas perto de ±6,8 m. O pé-direito é de 3,17 m. As passagens laterais ligam os três ambientes da ala oeste ao eixo central. O escritório, o banheiro e a área de serviço ficam a leste. Na frente, mantenha livre o arco de giro de `Estate/FrontDoor`.
2. **Hall.** Inspecione a escada central, o tapete, o relógio parado às 02h14 e as alturas de Lucas e Clara no batente esquerdo. Os degraus têm uma rampa de colisão contínua. No alto, o patamar termina em uma porta barrada a 3,36 m acima do piso local. O fundo da ala de serviço tem a entrada do porão. A porta da cozinha, o patamar e o porão são barreiras físicas com mensagens próprias.
3. **Estar.** No lado oeste, entre Z = 0 e −6,1, confira os dois retratos interativos, o livro vermelho, o sofá coberto, a lareira, a janela e o tubo da TV. O material `vhs_static.gdshader` recebe o estado elétrico. A televisão inicia sozinha quando o quadro é rearmado.
4. **Jantar.** Entre Z = −6,1 e −11, mantenha a passagem entre a mesa, o aparador e as portas. Quatro pratos e cartões definem os lugares. A cadeira desliza quando Lucas dá as costas. A chave da gaveta aparece depois de organizar os lugares.
5. **Cozinha.** Entre Z = −11 e −17, a torneira tem goteira espacial. Procure a foto perto da geladeira, a lista na despensa e a lata no fundo. O primeiro fusível interno fica nessa lata.
6. **Escritório.** A leste, na frente da casa, instale a mesa, a máquina, as contas, os recortes, a gaveta, o mapa com alfinetes e o gravador como um conjunto. A chave do jantar abre a gaveta com o segundo fusível. Os indícios do escritório ajudam a restaurar a gravação.
7. **Banheiro.** A leste, entre Z = −6,3 e −10,6, o nó `Mirror` usa `PlanarMirror.gd`, `Mirror/Reflection/Lens` e `mirror_dirty.gdshader`. A câmera virtual reflete o observador no plano X do vidro. A máscara 33 inclui o cenário e a camada exclusiva do reflexo. A câmera principal exclui a camada 6. O vidro fica fora da imagem que ele próprio recebe. A opção de reflexos reduz a largura do espelho de 960 para 448 pixels quando desligada.
8. **Eventos.** `Act1Manager.gd` registra os alvos Area3D, liga sinais e controla as dobradiças, a entrada, as mudanças de ambiente e o encerramento. `ActState.gd` contém a ordem sugerida, dependências, inventário, marcadores e gravação. `GroundFloor.gd` controla cadeira, pia, gaveta, iluminação intermitente, televisão e espelho. Guarde os identificadores de ação se trocar um objeto de lugar. Atualize `ROOM_TARGETS`, `SitePlan.gd` e `tests/Route.gd` quando mudar coordenadas.

A trama segue a fita, a guarita, o portão, o galpão, a recuperação das linhas, o gerador, o poço, a janela, a varanda e o térreo. Ao cruzar a porta vêm o impacto, a trava e a chuva abafada. Depois dos dois fusíveis, o quadro alimenta a escada e a TV. A investigação da TV prepara o banheiro. Ao encarar o espelho ocorre a aparição de 30 passos físicos. Virar o corpo aciona os passos na escada e encerra o ato.

### 4 · Regenerar cenas com os scripts de construção

Faça as alterações nos geradores em uma cópia versionada. A reconstrução regrava os arquivos gerados, inclusive edições manuais feitas neles. `Exterior.tscn` é o ponto de montagem e permanece independente dos quatro geradores.

Nos exemplos de PowerShell, defina a variável com o endereço do seu executável de console do Godot 4.8. Abra o terminal na pasta que contém `project.godot`.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
& $Godot --version
& $Godot --headless --path . --import
& $Godot --headless --path . --script res://tools/BakeAct.gd -- Landscape Homestead Roadside HouseInterior
& $Godot --headless --path . --import
& $Godot --headless --path . --fixed-fps 60 --script res://tests/Reach.gd
& $Godot --path .
```

Para gerar apenas a casa, mantenha somente `HouseInterior` depois de `--`. Sem argumentos, o gerador produz os quatro conjuntos. `tools/SetBuilder.gd` cria malhas, materiais, colisões, luzes e pontos de ação. `tools/Props.gd` acrescenta os materiais e objetos de cena. Os binários `.res` ficam sob `assets/act/`. O terreno fornece 2.795 árvores e 28.306 instâncias de vegetação rasteira na configuração entregue.

A geração das texturas é separada. Após editar os originais de `tools/masters/`, execute `& $Godot --headless --path . --script res://tools/DetailBake.gd` e importe novamente. Madeira, tábuas e metal usam mapas de 2048 px. As demais famílias geradas por essa ferramenta usam 1024 px. Os recortes, inscrições e o atlas de fotos têm formatos próprios.

#### Regenerar a papelaria

Os arquivos de impressão já acompanham o projeto. Execute esta sequência apenas ao alterar o papel, as gravuras ou o desenho dos objetos. Use uma cópia de trabalho, pois as ferramentas regravam `fibras.res`, `tinta.res` e `objetos.webp`. O último gerador requer renderização gráfica para compor a folha de 2048 × 2048.

```powershell
& $Godot --headless --path . --script res://tools/FibreBake.gd
if ($LASTEXITCODE -ne 0) { throw "Falha no papel" }
& $Godot --headless --path . --script res://tools/InkBake.gd
if ($LASTEXITCODE -ne 0) { throw "Falha nas gravuras" }
& $Godot --path . --rendering-driver vulkan --audio-driver Dummy --script res://tools/PrintBake.gd
if ($LASTEXITCODE -ne 0) { throw "Falha nos objetos" }
& $Godot --headless --path . --import
```

`InkBake.gd` transforma a luminância de `assets/art/estampas.png` em cobertura de tinta com níveis de mipmap. A exportação usa `tinta.res`. A imagem original integra o projeto editável. Os impressos no mundo conservam a escrita em português do sítio. A versão de leitura no caderno acompanha o idioma escolhido.

Para exportar apenas as duas folhas de mapa e o verso do bilhete de Helena, abra uma pasta de saída fora do projeto. O comando desenha as mesmas páginas com o triplo da resolução lógica. A opção `--english` depois do caminho seleciona a versão em inglês.

```powershell
$Pasta = Join-Path $env:TEMP "Folhas-de-Lucas"
& $Godot --path . --rendering-driver vulkan --audio-driver Dummy --script res://tools/MapSheets.gd -- $Pasta
if ($LASTEXITCODE -ne 0) { throw "Falha nas folhas" }
Get-ChildItem $Pasta -Filter "*.jpg"
```

### 5 · Conferir o renderizador e o som

As três configurações completas estão na raiz. As propriedades da atmosfera pertencem ao recurso `Environment`, dentro de `scenes/Atmosphere.tscn`. Edite-as no Inspector em `Atmosphere/WorldEnvironment`. O controlador ajusta exposição, luz ambiente e densidade ao entrar na casa.

| Local | Valores na edição entregue |
|---|---|
| `project.godot`, aplicação | `run/main_scene="res://scenes/MainMenu.tscn"`, versão `1.2.1` |
| Tela | viewport 1920 × 1080, tela cheia `mode=3`, `canvas_items`, proporção `expand`, HiDPI e VSync |
| Renderização | `renderer/rendering_method="forward_plus"`, `rendering_device/driver.windows="vulkan"`, escala 3D `1.0`, `msaa_3d=2` (4×), TAA desligado |
| Luz e reflexos | sombras direcionais e atlas local de 4096 px, filtros suaves nível 3, 8 posições no atlas de reflexos, resolução 256 |
| Atmosfera | ACES `tonemap_mode=3`, `glow_enabled=true`, limiar HDR 1,33, intensidade 0,83, SSAO e SSIL ativos, SSIL com raio 2,6 e intensidade 0,55 |
| Neblina | `volumetric_fog_enabled=true`, densidade externa 0,018 e interna 0,003, comprimento 63 m, volume 128 × 128 × 64 |
| Física | Jolt, 60 passos/s. Arquitetura na camada 1, jogador na 2, interações na 3 |
| Som | `driver/mix_rate=48000`, `buses/default_bus_layout="res://default_bus_layout.tres"` |
| Buses | Master com limitador a −1 dB, Ambience e Heartbeat a −3 dB, SFX e House a −1,5 dB, Music a −3,098 dB por padrão |

A música de abertura `assets/music/chave-de-casa.ogg` toca em `MainMenu/Theme` e segue o controle **Música do menu** em **Opções**. A faixa original em WAV fica em `tools/masters`.

A luz indireta usa o céu procedural, ReflectionProbes, SSAO e SSIL. SDFGI está desligado. O volume global é complementado por FogVolumes na mata, na estrada, no poço, no galpão, na alameda, na varanda e dentro da casa. Materiais ORM usam vermelho para oclusão, verde para rugosidade e azul para metalicidade. Folhas, tecido rasgado e teias usam recortes. Madeira molhada, carro, azulejos e pedras do poço recebem acabamento de verniz ou película de água.

### 6 · Exportar Ecos.exe

1. Em **Editor → Gerenciar modelos de exportação**, instale os modelos oficiais da mesma versão do editor, `4.8.stable`. Para usar somente Windows, o modelo Release é `windows_release_x86_64.exe`.
2. Em **Projeto → Exportar**, selecione **Windows Desktop**, já configurado em `export_presets.cfg`. Confirme a arquitetura `x86_64`, **Embed PCK** ativado, console de depuração desligado e assinatura desativada para esta edição de teste.
3. Conserve no filtro de arquivos adicionais `*.txt,assets/audio/reels/index.json`. O catálogo JSON é aberto em tempo de jogo. Ferramentas, testes e documentação são excluídos do pacote executável.
4. Crie a pasta `build` na raiz. Selecione **Exportar projeto**, desmarque **Exportar com depuração** e escolha `build/Ecos.exe`. O arquivo inclui os recursos do jogo. Copie as licenças e os créditos ao distribuir.
5. Abra o executável em uma pasta limpa, fora da pasta de uma exportação antiga. Confira a arte, inicie, ligue a lanterna, examine o carro, consulte o mapa e faça uma pausa. Para a verificação automática, use o comando abaixo ou o roteiro em [docs/TESTING.md](docs/TESTING.md).

O mesmo processo no PowerShell, com `$Godot` definido na etapa 4, é o seguinte.

```powershell
New-Item -ItemType Directory -Path .\build -Force | Out-Null
& $Godot --headless --path . --import
if ($LASTEXITCODE -ne 0) { throw "Falha na importação" }
& $Godot --headless --path . --export-release "Windows Desktop" .\build\Ecos.exe
if ($LASTEXITCODE -ne 0) { throw "Falha na exportação" }
$Teste = Start-Process -FilePath .\build\Ecos.exe -ArgumentList "--","--verify-act1","--pictures" -PassThru -Wait
$Teste.ExitCode
```

O diagnóstico abre o menu, passa pela estrada e pelo caderno e fecha o aplicativo sem gravar uma partida. O retorno esperado é 0. As onze capturas `ato-i-*.png` documentam menu, estrada, mapa, alfinete, envelope, verso, térreo, carta, leitor, arquivo de cartas e próximo verso. Elas ficam em `%APPDATA%\Godot\app_userdata\Echoes of Santa Mônica`. Abra `Ecos.exe` sem parâmetros para jogar.

### 7 · Material de apoio

- [Como gerar e conferir a atualização de Windows](tools/update/README.md)
- [Áudio e nomes exatos dos arquivos](docs/AUDIO.md)
- [Como os componentes da v1 foram adaptados](docs/PORT.md)
- [Testes, medições e limites da validação](docs/TESTING.md)
- [Soluções dos mecanismos, com spoilers dos enigmas](docs/SOLUCOES.md)

A meta de duração é de duas horas na primeira partida. O jogo registra o tempo total e as três etapas. Os testes automatizados resolvem os mecanismos com respostas conhecidas e não medem a duração de uma primeira investigação humana.
