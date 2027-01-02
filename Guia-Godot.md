# Ecos de Santa Mônica
## Ato I · A Volta para Casa · 1.6.0

Jogo de terror e investigação em primeira pessoa para Windows x86-64. Lucas Mendes, restaurador de áudio de 28 anos, retorna ao sítio vinte anos depois da noite de 14 de novembro de 2006. Uma fita de doze segundos dá início ao percurso. A primeira visita à casa abre duas rotas para consertar o guincho. Lucas pode investigar o andar superior e os cômodos ocultos ou seguir as pistas no sítio. O ato termina no térreo. A porta do porão continua trancada.

**Para jogar**, extraia o pacote do Windows e abra `Ecos.exe` em uma pasta nova. O menu **Opções** indica a versão instalada. Quem já tem o jogo pode usar o atualizador local. Consulte [LEIA-ME.md](LEIA-ME.md).

**Para editar**, clone o repositório ou baixe o [projeto completo da versão 1.6.0](https://github.com/synisterxz/JOGO-TERROR/archive/refs/tags/v1.6.0.zip), com `project.godot`, `assets` e `tools/masters`. A distribuição usa o Godot 4.8 estável padrão, GDScript e Forward+ sobre Vulkan. A importação e a execução do jogo dispensam Python. O gerador de áudio é uma ferramenta opcional.

### 1 · Abrir e testar o projeto

1. Extraia o diretório `JOGO-TERROR-1.6.0` inteiro em um caminho novo e gravável. Confira a presença de `project.godot`, `scenes/Exterior.tscn`, `scenes/HouseInterior.tscn` e `assets/act`.
2. No Gerenciador de Projetos do Godot 4.8 Standard, escolha **Importar** e selecione `project.godot`. Espere a primeira importação de imagens, sons, fontes e scripts acabar.
3. Pressione **F5** para abrir o menu. A arte deve mostrar a casa sob chuva. Escolha **Iniciar jogo**. Ao testar novamente, use **Continuar** para retomar ou **Novo jogo** para reiniciar.
4. Para ir direto ao ponto inicial durante a edição, abra `scenes/Exterior.tscn` e pressione **F6**. O controlador lê as entradas e grava pontos de retomada. Os testes em `tests/` usam modo de ensaio ou um diretório de teste separado.
5. Para inspecionar a casa, abra `scenes/HouseInterior.tscn` para o térreo original e `scenes/Manor.tscn` para as alas e o andar superior. Jogue pelo mundo integrado em `Exterior.tscn`. A casa recebe jogador, áudio, tempestade e progressão do nó pai.

#### Onde editar

| Caminho relativo à raiz | Função |
|---|---|
| `project.godot`, `default_bus_layout.tres`, `export_presets.cfg` | Entrada, renderização, física, ações, áudio e exportação |
| `scenes/` | 31 cenas nativas, incluindo a matriz arquitetural da v1, o mundo montado, a casa e as interfaces |
| `scripts/` | Controladores de jogo, atores, inventário, diário, mecanismos, gravação local e opções |
| `shaders/` | Céu, trilha, chuva, partículas, tecido, tela de chegada, água, vidro, negativos, luminosidade nos lampiões, marcas de ferimentos, pele das mãos e VHS |
| `assets/act/` | Malhas, superfícies e dados gerados por conjunto |
| `assets/night/` | Quatro famílias de superfícies com mapas de cor, ORM e normais a 1024 px |
| `assets/models/` | Mão da lanterna, mão da pistola e pose de arremesso em GLB com deformações dos dedos |
| `assets/music/` | Abertura e duas variações de Lastro em Ogg Vorbis |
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
- **Mapa.** `scripts/Survey.gd` lê as alturas reais e traça as curvas de nível. A busca A* segue as trilhas de `SitePlan`, contorna o tronco na estrada pelo lado esquerdo e cruza o portão aberto. `PocketAtlas.gd` desenha as trilhas, os marcos da propriedade, as três peças do guincho e 14 pontos numerados. O painel distingue a distância em linha reta do comprimento da trilha. `GroundPlan.gd` mostra o andar atual, o cômodo de Lucas, o mobiliário e os acessos bloqueados. Use **M**, a roda do mouse ou **+** e **−**, arraste ou use as setas. **0** ajusta a folha, **C** localiza Lucas e **T** alterna a trilha exterior. **A** e **D** percorrem achados acessíveis. Após pegar a chave do relógio e ler o bilhete, **1**, **2** e **3** escolhem capela, lavanderia e ponto de ônibus no mapa exterior. **X** retoma o objetivo.
- **Alfinetes.** No mapa ou na planta, use o botão direito para marcar, mover ou retirar um ponto da folha. **G** centraliza a marca ou fixa a primeira na posição de Lucas. **Shift + G** renova a marca em Lucas. **Delete** remove a marca. Cada uma das três folhas tem marca própria.
- **Correspondência.** Oito documentos ganharam versos em português e inglês. `CaseFile.gd` conserva os registros principais. `Correspondence.gd` organiza títulos, categorias e versos. `EvidencePage.gd` separa letra cursiva, anotações e datilografia. Use **Tab** e **1** a **4** para ver tudo, cartas, achados ou fotos. **F** vira o papel, **V** abre o leitor ou amplia a foto. **Esc** fecha primeiro a ampliação. Na aba **Cartas**, a fita vermelha indica versos por ler. **N** ou o contador abre o próximo deles. Na bancada de fita, **F** continua invertendo o trecho.
- **Inventário.** **I** abre os pertences. `CaseFile.ITEMS` contém os 45 nomes. `FieldKit.gd` desenha os ícones e informa o uso ou a lembrança de cada objeto. `ActState.INSTALLED_AT` relaciona as peças aos mecanismos. O sinal `item_found` dispara uma vez na coleta. **Q** relembra o destino.
- **Bancada.** `WorkHands.gd` interpreta os gestos e `WorkArt.gd` desenha o ábaco, o pluviômetro, a bomba e o guincho. A lógica de `BenchPuzzle.gd` é a mesma no teclado e no mouse. O progresso dos mecanismos de campo e dos rolos opcionais usa chaves distintas.
- **Objetos.** `Keepsakes.gd` e `Instruments.gd` desenham o envelope, as fichas, as fitas e os mecanismos. `PrintedClues.gd` posiciona os impressos em 3D. Ele acompanha a retirada do envelope, a posição de cada cartão e a linha de algodão no mapa da parede. O shader `printed_paper.gdshader` limita a luz direta sobre o papel a curta distância. O alcance das interações continua definido pela cena 3D.
- **Progresso.** O nome do projeto, o local do arquivo salvo e a revisão 3 do formato permanecem os mesmos do Ato I 1.1. A seção opcional `paper` de `ActState.gd` guarda os alfinetes e os versos vistos. Os arquivos de 1.2.1 conservam as anotações. Nos mais antigos, sem `paper`, a leitura começa sem marcas. Quando uma partida anterior já chegou ao mecanismo do poço, a migração preserva o guincho montado.

#### Perseguições e abrigo

A câmera, a colisão e os objetos do mapa funcionam no mesmo mundo. O gerenciador cria os serviços de jogo durante `_ready()`. Para preservar a ordem de inicialização, mantenha a cena montada como no próximo quadro.

1. `NightLights.gd` posiciona `Holster.tscn` na casa e 30 instâncias de `Sanctuary.tscn` sobre os triângulos do terreno antes de coletar as áreas de interação. As 13 luminárias que já existiam completam a rede. As áreas da pistola e das seis reservas fazem parte dos 83 alvos registrados no mapa atual. `PocketAtlas.gd` consulta as mesmas posições para desenhar os símbolos e raios de luz.
2. `NightHunt.gd` dirige os encontros e acompanha abrigo, ruído, ferimentos e recuperação. `EchoHunter.gd` move cada corpo com colisão e verifica a visibilidade, inclusive nas investidas. `HunterPose.gd` articula os membros e busca o piso com raios. `NightFX.gd` e os shaders de partículas cuidam dos insetos, da poeira e dos fragmentos de porcelana.
3. `Sidearm.gd` equipa o modelo na câmera. O disparo usa máscara 9 e separa a cabeça do corpo. A lanterna exclui a camada visual da arma para evitar o brilho excessivo da mira. `SurvivalInk.gd` desenha a munição e os avisos contextuais. O campo opcional `sidearm` da revisão 3 aceita um save anterior sem pistola e mantém o inventário e as marcações existentes.
4. `NightHunt.FORCE` aponta para as 15 bancadas com alternativa barulhenta. `SilverPrint.FRAMES` contém os quatro planos das fotografias. O teste de foco lê o ponto real do raio, a direção da lanterna e a carga. Ao completar a ação, `Act1Manager._solve` preserva a progressão normal e consome a montagem pendente.
5. `Nocturne.gd` mantém as duas gravações de exploração e perseguição sincronizadas no canal `Music`. A tensão informada pelo jogo regula o volume relativo das camadas. Consulte [o guia de som](docs/AUDIO.md).

#### Telefone, moeda e audição na edição 1.5.0

Na chamada `NightHunt.bind`, `HouseLine.gd` instancia `Callbox.tscn` como filho de `HouseInterior`. A placa se apoia na parede esquerda do hall. O gancho, o fone, o disco, a lâmpada e o troco têm movimentos separados. Uma área de interação da camada 4, além dos 83 alvos coletados na inicialização, funciona só com o jogador no interior.

`TokenFlight.gd` prende `TossHand.tscn` e uma cópia de `Token.tscn` à câmera, na camada 64 da arma. Outra cópia percorre a cena física. A ação `toss`, em **G**, calcula a trajetória e o primeiro contato em passos de 1/60 s. `SurvivalInk.gd` projeta a curva, o impacto, o retorno e o aviso de ruído. A tecla do alfinete continua disponível na planta.

`HallSound.gd` cria uma grade A* de 23,6 cm a partir da colisão do térreo. `EchoHunter.gd` percorre a rota até o último som. A grade é refeita na troca de ambiente ou ao mover a cadeira. `HunterPose.gd` articula o véu, o disco e os sinos de `Listener.tscn`. As marcas `token`, `line_heard`, `line_survived` e `line_reply` ficam na revisão 3 do perfil. A posição de uma criatura ou de uma moeda no ar é transitória.

Para repetir as ligações, abra **I**, selecione a moeda e use **L**. **F** escolhe a chamada quando ambas já foram ouvidas. **V** abre a leitura ampliada. `Investigation.gd` confere as marcas da partida antes de mostrar os controles. `EvidencePage.gd` desenha a moeda e o texto no papel. A ficha usa os mesmos arquivos e as mesmas legendas de `HouseLine.caption`. O áudio do caderno não produz eventos de perseguição.

### 2 · Montar Exterior.tscn

A cena já vem montada e pode ser editada diretamente. Para reconstruí-la em outra cópia do projeto, crie um **Node3D** chamado `Exterior`, anexe `res://scripts/Act1Manager.gd` e salve em `res://scenes/Exterior.tscn`. Use **Instanciar cena filha** na ordem abaixo. Todas as instâncias ficam na raiz, sem rotação, com escala unitária. Mantenha os nomes exatos para os caminhos usados em `@onready`.

| Nó filho | Recurso ou tipo | Posição local em metros |
|---|---|---|
| `Atmosphere` | `scenes/Atmosphere.tscn` | (0, 0, 0) |
| `Estate` | `scenes/Homestead.tscn`, renomear a instância para `Estate` | (0, 0, 0) |
| `Landscape` | `scenes/Landscape.tscn` | (0, 0, 0) |
| `Roadside` | `scenes/Roadside.tscn` | (0, 0, 0) |
| `HouseInterior` | `scenes/HouseInterior.tscn` | (0, 1.56, 0) |
| `Manor` | `scenes/Manor.tscn` | (0, 1.56, 0) |
| `AudioManager` | Node3D com `scripts/AudioManager.gd` | (0, 0, 0) |
| `Player` | `scenes/Player.tscn` | (3.21, 0.021, 139.56) |
| `Storm` | `scenes/Storm.tscn` | (0, 0, 0) |
| `Perches` | `scenes/Perches.tscn` | (0, 0, 0) |
| `Puddles` | `scenes/Puddles.tscn` | (0, 0, 0) |
| `WeatherFX` | `scenes/WeatherFX.tscn` | (0, 0, 0) |
| `HUD` | `scenes/HUD.tscn`, CanvasLayer | Camada 8 |

1. **Terreno.** Considere 1 unidade igual a 1 metro e norte na direção −Z. A soleira é a origem horizontal. `scripts/SitePlan.gd` define os pontos de interesse, o traçado usado pelo mapa e o limite de 150 m em cada sentido. A área nominal é de 300 × 300 m, com uma faixa de terreno além da borda para cobrir o horizonte. A malha, as alturas de colisão e o posicionamento das árvores usam os mesmos triângulos. `tools/Landscape.gd` gera cinco variações de árvore. Reserve a casca opaca para a superfície 11 e as folhas para 34 e 35. As raízes atravessam a superfície do solo e os ramos alcançam o eixo dos recortes da copa. `Serra/WellApron` contém apenas uma cópia do piso do poço, fora das árvores instanciadas.
2. **Propriedade.** `tools/Homestead.gd` deriva a fachada, a varanda, o galpão, o poço e o portão de `scenes/Estate.tscn`. Guarde essa matriz para poder gerar de novo. No mundo jogável, instancie somente `Homestead.tscn` para esse conjunto. `Roadside` acrescenta o carro, a árvore caída, a guarita, pontos de pesquisa, relés e gerador. Pontos úteis no plano X/Z são o carro (6.4, 136), a guarita (−10, 80), o portão (−2.184, 63), o galpão (81, 7), o gerador (87, 10), o poço (−22, 43) e a porta (0, 0).
   - Mantenha `Estate/ServiceMast` junto aos terminais dos fios da fachada. `Roadside` contém o balanço, as placas, os postes e as peças de coleta. Cada objeto `Find_` deve desaparecer ao receber o item correspondente.
   - Em `Estate`, separe a estrutura do poço dos componentes `Axle`, `Winch` e `WellRope`. Teste os três estados com as peças ausentes, o guincho montado e o balde erguido. Após gerar as malhas, rode `tests/Forest.gd` e `tests/Supports.gd` para checar as árvores, as patas dos corvos e os cabos.
3. **Jogador.** Em `Player.tscn`, mantenha `CharacterBody3D` na camada física 2, máscara 1, cápsula de 1,78 m, pivô `CameraJuice` em Y = 1,646 m, câmera com FOV de 67° e `AudioListener3D` ativo. O `RayCast3D` chamado `InteractionSystem` aponta a (0, 0, −3.25), com máscara 5 e detecção de áreas. Os volumes de uso ficam na camada física 3, valor 4. O alcance padrão de interação é 2,45 m. O raio também considera as paredes.
4. **Temporal.** `StormController.gd` liga céu, relâmpagos, vidros e luzes. O trovão chega depois de distância / 343 segundos. Os corvos são instâncias de `Crow.tscn` em `Perches`. A proximidade e a luz sem obstáculo alertam o bando. `WeatherFX.tscn` contém sete sistemas GPUParticles3D para chuva, respingos, bruma, poeira, memórias, papel e goteiras.
5. **Água.** `Puddles.tscn` usa duas câmeras de reflexão, uma para o solo e outra para a varanda. `scripts/Puddles.gd` coloca as poças nas cotas 0,014 m e 1,572 m. Os SubViewports compartilham o cenário, refletem a câmera e renderizam a máscara 8. A água fica fora da própria reflexão. O shader `rain_puddle.gdshader` recebe os impactos dos passos.
6. **Interface.** `MainMenu.tscn` e `HUD.tscn` instanciam `Arrival.tscn` com as artes da v1. `Backdrop.gd` reaplica as âncoras de tela inteira ao iniciar e escolhe a imagem pela proporção da janela. `Letterpress.gd` carrega as três fontes locais. O jogo inicia em português em um perfil limpo.
7. **Teste.** Com F6, mire no envelope do porta-malas. Depois de ler com E, abra o mapa com M. Feche com Esc. A trilha sonora ambiente deve voltar e o controle da câmera deve ser recuperado.

### 3 · Montar a casa e conferir as ligações

O gerador `tools/HouseInterior.gd` chama, em ordem, `props()`, `build_shell()`, `hall()`, `living()`, `dining()`, `kitchen()`, `bathroom()`, `study()`, `service()` e `reflections()`. Cada chamada cria as malhas e os volumes correspondentes. A raiz usa `scripts/GroundFloor.gd`. O piso interno local é Y = 0. Some 1,56 m somente na instância em `Exterior`.

1. **Casca e circulação.** A frente conserva os 13,6 m da casa de infância. As duas alas ampliam os fundos para 25,52 m. A profundidade é de 16,74 m. A planta recorta os dois cantos da frente. O pé-direito é de 3,17 m. As salas do térreo se comunicam com o jardim de inverno a oeste e a oficina a leste. Deixe livre o arco de `Estate/FrontDoor`.
2. **Hall e escadas.** Inspecione o tapete, o relógio parado às 02h14 e as alturas de Lucas e Clara no batente esquerdo. A escada central chega a uma grade com o símbolo do sol. As marcas, a chave e o bilhete liberam a interação. A segunda escada liga a costura à ala de serviço. Ambas têm rampas físicas contínuas e vãos no piso superior. As saídas dos fundos e do porão continuam barradas.
3. **Estar.** No lado oeste, entre Z = 0 e −6,1, confira os dois retratos interativos, o livro vermelho, o sofá coberto, a lareira, a janela e o tubo da TV. O material `vhs_static.gdshader` recebe o estado elétrico. A televisão inicia sozinha quando o quadro é rearmado.
4. **Jantar.** Entre Z = −6,1 e −11, mantenha a passagem entre a mesa, o aparador e as portas. Quatro pratos e cartões definem os lugares. A cadeira desliza quando Lucas dá as costas. A chave da gaveta aparece depois de organizar os lugares.
5. **Cozinha.** Entre Z = −11 e −17, a torneira tem goteira espacial. Procure a foto perto da geladeira, a lista na despensa e a lata no fundo. O primeiro fusível interno fica nessa lata.
6. **Escritório.** A leste, na frente da casa, instale a mesa, a máquina, as contas, os recortes, a gaveta, o mapa com alfinetes e o gravador como um conjunto. A chave do jantar abre a gaveta com o segundo fusível. Os indícios do escritório ajudam a restaurar a gravação.
7. **Banheiro.** A leste, entre Z = −6,3 e −10,6, o nó `Mirror` usa `PlanarMirror.gd`, `Mirror/Reflection/Lens` e `mirror_dirty.gdshader`. A câmera virtual reflete o observador no plano X do vidro. A máscara 33 inclui o cenário e a camada exclusiva do reflexo. A câmera principal exclui a camada 6. O vidro fica fora da imagem que ele próprio recebe. A opção de reflexos reduz a largura do espelho de 960 para 448 pixels quando desligada.
8. **Eventos.** `Act1Manager.gd` registra os alvos Area3D, liga sinais e controla as dobradiças, a entrada, as mudanças de ambiente e o encerramento. `ActState.gd` contém a ordem sugerida, dependências, inventário, marcadores e gravação. `GroundFloor.gd` controla cadeira, pia, gaveta, iluminação intermitente, televisão e espelho. Guarde os identificadores de ação se trocar um objeto de lugar. Atualize `ROOM_TARGETS`, `SitePlan.gd` e `tests/Route.gd` quando mudar coordenadas.

A ida à casa exige o diário da guarita e o cadeado do portão. O rádio do carro é opcional. Na primeira entrada, a porta bate uma vez e a chuva fica abafada. Examine o batente, o relógio e o livro vermelho. Use **E** na porta para correr o ferrolho e poder voltar ao sítio. `ActState.indoors()` informa o lado atual da porta. A marca `inside` registra a primeira entrada. `tests/Crossings.gd` verifica a ida e a volta com gravações nos dois lados.

O bilhete indica duas rotas. Suba, examine o móbile de Clara, siga a trilha das três peças no andar superior e ligue a reserva na oficina. Para seguir a busca antiga, saia da casa antes de abrir a grade. Explore a capela, a lavanderia e o ponto de ônibus, depois a caixa de correio, o galpão, os relés e o gerador. Em ambos os casos, monte o guincho no poço e recupere a chave. De volta à casa, o quadro exige essa chave e dois fusíveis. Ele alimenta a escada e a TV. A investigação da TV prepara a aparição no banheiro. Ao virar o corpo diante do espelho, Lucas ouve passos na escada e o ato termina.

| Peças na bancada | Poço depois da montagem |
|---|---|
| ![Montagem da roldana, da corda e da manivela](.github/previa/Guincho.png) | ![Guincho e balde na cena exterior](.github/previa/Poco.jpg) |

#### Alas, andar superior e perseguição

1. Confira o alinhamento de `HouseInterior` com `Manor`. As duas raízes compartilham o deslocamento de 1,56 m. A galeria fica a Y = 4,918 m no mundo. O segundo piso começa 3,358 m acima da origem local. Use as cotas de `ManorPath.gd` ao editar as rampas.
2. Em `ManorForge.gd`, mantenha os seis painéis em grupos separados com o filho `Solids`. O desenho da folha desliza e a colisão de acesso só é desativada no fim do curso. Cada abertura avisa a malha de navegação. Ajuste `BANDS` e os pontos dos lances de escada se deslocar paredes ou passagens. A amostragem usa a colisão Jolt em passos de 25 cm.
3. Deixe o controlador de perseguição criar o Ferrolho. Ao mexer no móbile, ele procura Lucas. O objeto permanece entre as idas ao jardim e as passagens de andar. O perseguidor pode ser atraído pelo impacto da moeda. O evento do telefone tem prioridade. O retorno ao exterior suspende a perseguição interna.
4. As duas salas secretas têm acessos e saídas independentes. Atualize as marcações em `ActState.gd` e as plantas em `GroundPlan.gd` junto com a geometria. Teste o ajuste com `HouseRoute`, `Ferrolho`, `ManorSave`, `AtlasWings` e `ManorRun`.

### 4 · Regenerar cenas com os scripts de construção

Faça as alterações nos geradores em uma cópia versionada. A reconstrução regrava os arquivos gerados, inclusive edições manuais feitas neles. `Exterior.tscn` é o ponto de montagem e permanece independente dos geradores de malha.

Nos exemplos de PowerShell, defina a variável com o endereço do seu executável de console do Godot 4.8. Abra o terminal na pasta que contém `project.godot`.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
& $Godot --version
& $Godot --headless --path . --import
& $Godot --headless --path . --script res://tools/BakeAct.gd -- Landscape Homestead Roadside HouseInterior ManorForge
& $Godot --headless --path . --import
& $Godot --headless --path . --fixed-fps 60 --script res://tests/Reach.gd
& $Godot --path .
```

Para gerar apenas a casa, mantenha `HouseInterior ManorForge` depois de `--`. Sem argumentos, o gerador produz os cinco conjuntos. `tools/SetBuilder.gd` cria malhas, materiais, colisões, luzes e pontos de ação. `tools/Props.gd` acrescenta os materiais e objetos de cena. Os binários `.res` ficam sob `assets/act/`. O terreno fornece 2.362 árvores e 26.644 instâncias de vegetação rasteira na configuração entregue.

A geração das texturas é separada. Após editar os originais de `tools/masters/`, execute `& $Godot --headless --path . --script res://tools/DetailBake.gd` e importe novamente. Madeira, tábuas e metal usam mapas de 2048 px. As demais famílias geradas por essa ferramenta usam 1024 px. Os recortes, inscrições e o atlas de fotos têm formatos próprios.

#### Reconstruir a iluminação e os personagens

Os recursos já vêm prontos. Para alterar as texturas, edite `tools/NightSkins.gd`. Para mudar silhuetas e articulações, edite `CreatureForge.gd`, `WeaponForge.gd`, `LampForge.gd`, `ListenerForge.gd` ou `LineForge.gd` em `tools/`. `NightForge.gd` fornece as malhas, as UVs e o acabamento. Execute as etapas na ordem abaixo para que o construtor carregue as texturas reimportadas.

```powershell
& $Godot --headless --path . --script res://tools/NightSkins.gd
& $Godot --headless --path . --import
& $Godot --headless --path . --script res://tools/BakeNight.gd -- Watchman Hound Sidearm Holster Sanctuary Callbox Token TossHand Listener Lock Torch
& $Godot --headless --path . --import
& $Godot --headless --path . --fixed-fps 60 --script res://tests/Night.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/ShadowRoute.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/NoisyRoute.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/Line.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/LineSave.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/LineDanger.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/LineBook.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/LineTour.gd
& $Godot --headless --path . --fixed-fps 60 --script res://tests/AudioLoad.gd
```

O ensaio de sobrevivência mede o desvio entre a base de cada poste novo e a colisão do chão. A segunda verificação simula uma partida 1.3.0, a coleta da arma e o retorno ao quintal. `NoisyRoute` verifica as alternativas sem abrir as 19 bancadas. `Line` acompanha as duas chamadas e os impactos. `LineSave` usa um perfil 1.4.0. `LineDanger` provoca três golpes, testa a recuperação no hall e cruza a porta durante a segunda tentativa. `LineBook` testa o acesso às gravações no caderno nos dois idiomas. `LineTour` encena a fuga sem arma. `AudioLoad` exercita as 32 fontes de áudio em mudanças de ambiente, pausas e retomadas.

#### Mãos em primeira pessoa

Os três arquivos `assets/models/*.glb` estão prontos para importar. Para alterar as esculturas ou as poses, use o Blender 4.3.2 a partir da raiz do projeto. O script constrói a geometria, une os volumes, pinta a pele por vértice e exporta as deformações dos dedos. Execute em uma cópia. A geração substitui as três malhas.

```powershell
blender --background --factory-startup --threads 2 --python tools/SculptLucas.py
& $Godot --headless --path . --import
& $Godot --headless --path . --script res://tools/BakeNight.gd -- Sidearm Torch TossHand
& $Godot --headless --path . --import
```

`LucasHands.gd` instala o material `Lucas.gdshader`, seleciona a camada 7 e aplica a flexão. As poses se chamam Grip, Lantern e Token. A lanterna visível se retrai ao erguer a arma. A direção do cone continua seguindo `Flashlight.gd`. As mãos não devem aparecer na passagem de sombras ou na visão refletida de Lucas.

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
| `project.godot`, aplicação | `run/main_scene="res://scenes/MainMenu.tscn"`, versão `1.6.0` |
| Tela | viewport 1920 × 1080, tela cheia `mode=3`, `canvas_items`, proporção `expand`, HiDPI e VSync |
| Renderização | `renderer/rendering_method="forward_plus"`, `rendering_device/driver.windows="vulkan"`, escala 3D `1.0`, `msaa_3d=2` (4×), TAA desligado |
| Visibilidade | `occlusion_culling/use_occlusion_culling=true`, recorte por câmera e malhas em setores. Limiar de detalhe de 1 px em Automático e 0 em Máximo. [Comparação de cenas](docs/RENDER.md) |
| Luz e reflexos | sombras direcionais e atlas local de 4096 px, filtros suaves nível 3, 8 posições no atlas de reflexos, resolução 256 |
| Atmosfera | ACES `tonemap_mode=3`, `glow_enabled=true`, limiar HDR 1,33, intensidade 0,83, SSAO e SSIL ativos, SSIL com raio 2,6 e intensidade 0,55 |
| Neblina | `volumetric_fog_enabled=true`, densidade externa 0,018 e interna 0,003, comprimento 63 m, volume 128 × 128 × 64 |
| Física | Jolt, 60 passos/s. Arquitetura na camada 1, jogador na 2, interações na 3, regiões atingíveis dos inimigos na 4 |
| Som | `driver/mix_rate=48000`, `buses/default_bus_layout="res://default_bus_layout.tres"` |
| Buses | Master com limitador a −1 dB, Ambience e Heartbeat a −3 dB, SFX e House a −1,5 dB, Music a −3,098 dB por padrão |

A música de abertura `assets/music/chave-de-casa.ogg` toca em `MainMenu/Theme` e compartilha o controle **Música** com a trilha de tensão de `Nocturne.gd`. Os originais em WAV ficam em `tools/masters`.

A [nota de renderização](docs/RENDER.md) descreve as medições e as opções de detalhe. Mantenha `occlusion_culling/use_occlusion_culling=true`. Os volumes opacos são gerados por `tools/StructuralBake.gd`. O limite de erro é definido na câmera principal e nos três SubViewports. Verifique `tests/RenderIntegrity.gd` depois de reconstruir as malhas.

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

Na raiz do projeto, `python tools/verify_release.py .\build\Ecos.exe` valida os recursos embutidos da predefinição Windows Desktop. O verificador lê o executável sem alterar dados.

O diagnóstico abre o menu, testa a estrada, o caderno, o telefone, a moeda, a pistola, o negativo, os dois segredos da casa e as quatro criaturas e fecha o aplicativo sem gravar uma partida. O retorno esperado é 0. As 27 capturas `ato-i-*.png` documentam menu, estrada, mapa, alfinete, envelope, verso, térreo, carta, leitor, arquivo de cartas, próximo verso, peças no mapa, inventário, guincho, estojo, recado, negativo, Vigia, Farejador, telefone, Escuta, arremesso, galeria, estante, câmara escura, jardim de inverno e Ferrolho. Elas ficam em `%APPDATA%\Godot\app_userdata\Echoes of Santa Mônica`. Abra `Ecos.exe` sem parâmetros para jogar.

### 7 · Material de apoio

- [Como gerar e conferir a atualização de Windows](tools/update/README.md)
- [Áudio e nomes exatos dos arquivos](docs/AUDIO.md)
- [Como os componentes da v1 foram adaptados](docs/PORT.md)
- [Testes, medições e limites da validação](docs/TESTING.md)
- [Soluções dos mecanismos, com spoilers dos enigmas](docs/SOLUCOES.md)

A meta de duração é de duas horas na primeira partida. O jogo registra o tempo total e as três etapas. Os testes automatizados resolvem os mecanismos com respostas conhecidas e não medem a duração de uma primeira investigação humana.
