# Da v1 ao Ato I

O projeto em `project.godot` é a versão nativa. Os nomes JavaScript abaixo servem apenas de índice para quem conhecia a organização da v1. O jogo é executado pelo Godot.

| Componente na v1 | Onde encontrar no projeto nativo |
|---|---|
| Renderer.js e Lighting.js | `scenes/Atmosphere.tscn`, `scripts/StormController.gd` e `shaders/StormSky.gdshader` |
| TextureFactory.js | `assets/world/surfaces`, `assets/materials`, `tools/DetailBake.gd` e `tools/Props.gd` |
| ReflectiveSurfaces.js | ReflectionProbes do ambiente, `scenes/Puddles.tscn`, `scripts/PlanarMirror.gd`, `shaders/rain_puddle.gdshader` e `shaders/mirror_dirty.gdshader` |
| GPUParticles.js | `scenes/WeatherFX.tscn`, `scripts/WeatherFX.gd`, `shaders/WeatherPhysics.gdshader` e `shaders/WeatherSurface.gdshader` |
| AudioEngine.js | `scripts/AudioManager.gd`, `default_bus_layout.tres`, `scripts/ReelArchive.gd`, `assets/audio` e `assets/music` |
| Exterior.js | `scenes/Exterior.tscn` com `Homestead`, `Landscape` e `Roadside`. O layout em metros e as curvas do mapa ficam em `scripts/SitePlan.gd` |
| Player.js e CollisionManager.js | `scenes/Player.tscn`, `scripts/PlayerController.gd`, `CameraJuice.gd`, `Flashlight.gd` e `InteractionSystem.gd` |
| HUD.js | `scenes/MainMenu.tscn`, `scenes/HUD.tscn`, `scenes/Arrival.tscn`, `scripts/Letterpress.gd`, `FieldBook.gd`, `Investigation.gd` e `Reticle.gd` |

## O Ferrolho na edição 1.6.0

`ManorForge.gd` e `HouseInterior.gd` constroem uma casa contínua nos dois pisos. O gestor `Manor.gd` controla as grades, os atalhos, os objetos e o abrigo. A planta acompanha o andar com uma marca independente por folha. A rota do sítio permanece disponível e as duas rotas convergem no poço.

`HouseLock.gd` trata o perseguidor imortal, `ManorPath.gd` utiliza o mundo físico para montar a navegação e `HunterPose.gd` anima a máscara e as chaves. O carregamento da geometria e as [otimizações de renderização](RENDER.md) são independentes da percepção e do dano. Os três modelos originais de mão em GLB acompanham o código do Blender em `tools/SculptLucas.py`.

## Linha Morta na edição 1.5.0

O telefone de disco integra a primeira visita ao térreo e o retorno do poço. `HouseLine` alterna o toque, a voz, o silêncio, o encontro e a chamada de volta. As legendas estão em português e inglês, com interpretação em português brasileiro. A moeda de Clara tem desenho próprio no inventário e uma lembrança no caderno. O mapa distingue o aparelho da caixa da pistola.

`LineForge` constrói o aparelho, a mão enluvada e a moeda. `ListenerForge` constrói a Escuta, uma criatura de véu rasgado com um disco de latão no rosto. A luz vermelha do aparelho acompanha a campainha. Na parede do corredor, a foto mais próxima foi elevada para dar espaço ao aparelho.

`TokenFlight` simula o arremesso e `HallSound` traça rotas pela geometria. O sinal de ruído informa quando a Escuta foi distraída ou percebeu passos. Os dois inimigos anteriores também podem seguir a moeda. As antigas partidas mantêm o estado das bancadas, das cartas, da arma e dos alfinetes.

## Sobrevivência na edição 1.4.0

`NightHunt` coordena as aparições, os perseguidores com visão e audição e a recuperação de Lucas. O Vigia usa uma máscara rachada e se detém sob o facho da lanterna. O Farejador prepara um salto e pode ser evitado com um passo lateral. Os dois perseguem o jogador e recuam diante de uma área iluminada. O enredo, os itens e os tempos sobrevivem à queda. Depois do encerramento, a propriedade fica livre de perseguições.

`NightLights` mantém os postes do trajeto acesos antes de religar o gerador. O vento move as cabeças das luminárias e as luzes. Somam-se 30 lampiões, seis reservas de cartuchos e um estojo com a pistola na entrada. O Atlas reutiliza esses pontos. As quatro famílias de materiais de `assets/night` combinam rugosidade, metalicidade, oclusão, cor, verniz e normais para os dois corpos e os novos objetos. `Nocturne` acompanha cada perseguição em duas camadas no canal de música.

Os 30 mecanismos continuam acessíveis. Há alternativas em 19 deles. Forçar um mecanismo chama atenção. Iluminar e expor a fotografia consome carga. As duas escolhas preservam os registros e as recompensas. A restauração de 14 gravações continua opcional.

## Cenário e percurso da edição 1.3.0

`Landscape.gd` separa a alvenaria do poço das malhas de vegetação. As cinco copas usam casca opaca e folhagem com recorte. Galhos, folhas e raízes são posicionados em conjunto antes da distribuição pelo terreno. `Perches.tscn` traz 20 aves apoiadas em cercas, telhados, tronco e galho. `Roadside.gd` e `Homestead.gd` constroem as placas, os apoios dos cabos, as peças, o guincho e os demais objetos de cena. O gerador usa lona no índice 26, couro em 75 e recorte de teia apenas em 72.

O diário na guarita permite abrir o portão e entrar na casa. O relógio e o bilhete de Helena apontam de volta ao sítio. `Act1Manager.gd` distingue a visita inicial das travessias posteriores. `GroundFloor.gd` acompanha o lado atual da porta. O inventário de `CaseFile.gd` é projetado pelas descobertas de `ActState.gd`. `FieldKit.gd` usa os mesmos desenhos nos avisos, na bolsa e na bancada. `WorkHands.gd` e `WorkArt.gd` cuidam dos gestos e dos instrumentos de campo.

## Interface e papelaria preservadas da edição 1.2.1

A planta utiliza as paredes de `GroundPlan.gd` e as coordenadas de `ActState.ROOM_TARGETS`. No exterior, o caderno compartilha o levantamento topográfico com o painel do escritório. `Survey.gd` e `PocketAtlas.gd` projetam as duas vistas. `PrintedClues.gd` sincroniza os objetos impressos com o progresso restaurado.

`ActState.gd` valida as marcas do jogador na propriedade e no térreo e associa os versos lidos aos documentos recolhidos. `Investigation.gd` coordena os comandos, os indicadores de leitura e a escolha do próximo verso. O menu toca a composição “Chave de casa” no canal Music. `GameOptions.gd` salva o volume escolhido.

`RelicArt.gd` contém as molduras, ornamentos e gravuras comuns. `Correspondence.gd` controla a seleção de registros e os oito novos versos. `EvidencePage.gd` cuida da composição dos textos e do modo de leitura. `Instruments.gd` desenha os controles físicos e `Keepsakes.gd`, as peças do inventário.

## Recursos visuais preservados

Os arquivos abaixo foram comparados byte a byte com os correspondentes de `Ecos-de-Santa-Monica-Etapa-1.zip`. A cópia original de cada um permanece no projeto. O Godot cria seus próprios arquivos de importação.

```text
8e8d7d43877fb08a8db3bd0fd8feecbb7bf60eb4d2bd6b6e51d48a9c769a01be assets/art/chegada-vertical.webp
ef562a32a966a5cbeebd51d906129e8af533478d2cea1e5eea0610b127ef836b assets/art/chegada.webp
09941fb1c169c38fd414536b37690057fc01b3117a5c63dd6571186540c8f370 assets/fonts/cinzel.woff2
d80df8ff5aecd299a61549f9e29ab1ed0b9b05f4ea71d50fe978e07d5240b235 assets/fonts/cormorantgaramond.woff2
8c2def024c1bf31aacf3624ae3c4d701269b4ec3dc765c04830839f0d36b2d9e assets/fonts/manrope.woff2
```

## Progressão e persistência

- `scripts/Act1Manager.gd` recebe sinais da interação, da casa, dos corvos e do HUD. As cinco sequências de câmera e de encerramento dependem dos eventos no mundo.
- `scripts/ActState.gd` organiza os pré-requisitos e guarda uma fila de pistas. O save local registra posicionamento, direção, pilhas, itens, anotações, montagens, lado da porta, objetivo marcado no mapa, rolos restaurados e tempos por etapa.
- `scripts/GroundFloor.gd` controla o térreo. A alimentação do quadro é independente da sintonia de vídeo. O estado visual de Lucas e o da presença são exclusivos da câmera refletida.
- `scripts/CaseFile.gd` e `assets/audio/reels/index.json` guardam anotações, dicas de contexto e lembranças em português e inglês. A voz permanece em português.
- `scripts/BenchPuzzle.gd` modela os mecanismos. `LogSheet.gd` reserva duas colunas para a dedução e sete pontos para a linha do mapa. `PhotoLab.gd` extrai os quatro retratos da folha de contato. `ReelArchive.gd` monta os cortes dos rolos.
- A confirmação de uma ação grava o estado lógico. Durante uma sequência indivisível, o checkpoint espera o próximo ponto seguro. Uma interrupção antes do fim dessa sequência permite repeti-la.

## Créditos

As imagens de chegada, Cinzel, Cormorant Garamond e Manrope vieram da v1. A edição 1.2 acrescenta Caveat e Courier Prime do Google Fonts. As quatro cenas ficcionais do álbum e as nove gravuras de tinta foram criadas para o Ato I com OpenAI Image. A voz de Clara, as músicas de abertura e perseguição e parte dos efeitos foram gerados com OpenAI Sound. Atribuições de áudio estão em `assets/audio/CREDITS.txt`. As licenças do Godot e de terceiros estão em `assets/licenses`. Cada fonte tem sua licença OFL junto ao arquivo WOFF2 ou TTF.

## Limites

O Ato I percorre o sítio, o térreo e o piso superior. A presença do espelho segue uma sequência própria. A narrativa termina no térreo. O porão continua trancado.
