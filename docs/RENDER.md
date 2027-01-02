# O que o jogo desenha na versão 1.6.0

**Automático** é a opção inicial. Use **Máximo** em **Opções → Detalhe à distância** para manter a malha completa dos galhos a qualquer distância. Ambas mantêm a resolução e a qualidade configurada das luzes, texturas e sombras.

![Opções com detalhe à distância em Automático](../.github/previa/Opcoes.jpg)

## O que medimos

Executamos a mesma sequência de onze vistas em Godot 4.8 estável, Forward+, Vulkan por software no Linux, em 1.920 × 1.080. Os totais são a soma de um quadro por posição na janela principal. Não incluem todos os passes internos das câmeras auxiliares. Esses números medem o trabalho enviado ao renderizador. O ganho de FPS e o custo de CPU dependem do equipamento e precisam ser medidos numa placa física.

| Passe | Referência | Máximo | Automático | Variação |
|---|---:|---:|---:|---:|
| Chamadas da cena | 5.249 | 4.456 | 4.456 | -15,11% |
| Chamadas de sombra | 70.091 | 26.825 | 26.825 | -61,73% |
| Primitivas da cena | 5.063.879 | 3.909.103 | — | -22,80% |
| Primitivas de sombra | 76.259.393 | 44.376.759 | — | -41,81% |

A **referência** usa a casa da 1.6.0 com cenário, atores e luzes nas mesmas posições. O teste reúne a cerca e o terreno por material na memória, restaura o envio original de sombras e desliga a oclusão e a redução de índices. Isso permite isolar o efeito das mudanças gráficas sem trocar o mapa da casa.

A variação das chamadas compara a referência com Automático. Para primitivas usamos Máximo. No caminho de LOD do [Forward+ do Godot 4.8](https://github.com/godotengine/godot/blob/4.8-stable/servers/rendering/renderer_rd/forward_clustered/render_forward_clustered.cpp#L1129-L1148), o contador de primitivas pode omitir a multiplicidade das instâncias de um `MultiMesh`. Por esse motivo omitimos esses dois valores.

## Por posição

As duas primeiras colunas numéricas mostram a variação de chamadas da referência para Automático. As outras duas isolam a mudança visual de Máximo para Automático em 2.073.600 pixels por vista.

| Vista | Chamadas da cena | Chamadas de sombra | Erro médio por canal de 0 a 255 | Pixels com diferença acima de 6 |
|---|---:|---:|---:|---:|
| Estrada, vista da casa | +4,15% | -56,47% | 0,000716 | 81 |
| Estrada, vista oposta | +11,21% | -8,85% | 0,002522 | 305 |
| Mata | +11,44% | -32,12% | 0,002462 | 269 |
| Varanda de entrada | -41,15% | -53,82% | 0,000025 | 1 |
| Hall | -23,31% | -63,61% | 0,000000 | 0 |
| Escritório | -14,44% | -63,34% | 0,000000 | 0 |
| Cozinha | -2,05% | -75,86% | 0,000000 | 0 |
| Espelho | -30,47% | -69,98% | 0,000000 | 0 |
| Patamar | -23,03% | -62,13% | 0,000000 | 0 |
| Balaustrada | -21,86% | -64,88% | 0,000000 | 0 |
| Piano | -9,16% | -75,35% | 0,000000 | 0 |

Das onze vistas, as sete internas ficaram idênticas entre Máximo e Automático. A vista da estrada de costas para a casa foi a que mais mudou. Abra as duas capturas na mesma escala para comparar os galhos acima dos postes.

| [Máximo em 1080p](../.github/previa/Maximo.png) | [Automático em 1080p](../.github/previa/Automatico.png) |
|---|---|
| ![Estrada e postes com as malhas completas](../.github/previa/Maximo.png) | ![Mesmo ângulo com detalhe automático nos galhos](../.github/previa/Automatico.png) |

Na estrada e na mata, subdividir a cerca e o terreno aumenta as chamadas visíveis em algumas direções. Nesses mesmos pontos, a cena envia menos geometria e requer menos chamadas para as sombras. A varanda e a casa se beneficiam principalmente do recorte de áreas ocultas.

O teste entre a referência e Máximo também mostrou pequenas variações de iluminação. A maior diferença média ocorreu na balaustrada, com 0,229 em 255 por canal. Na inspeção das capturas ela se concentra nas bordas das sombras do lustre e do corrimão. Os dois modos do jogo conservam essas peças. Não é possível garantir imagens idênticas para toda câmera, driver e estado da tempestade.
## Como funciona

A escala 3D continua em 100%, com Forward+, Vulkan, MSAA 4× e mapas de sombras de 4.096 px para o sol e o atlas principal. O teste foi feito em 1.920 × 1.080. A seleção do detalhe dos galhos preserva os parâmetros de neblina, iluminação e reflexos.

- **Fora da câmera.** O Godot já descarta as caixas que ficam inteiramente fora do campo de visão de cada câmera. Dividimos o terreno em 144 setores e a cerca em 51 trechos para que uma ponta visível deixe de exigir a malha inteira. A colisão do terreno permanece contínua. A malha preserva os 194.680 triângulos originais e a cerca preserva seus 37.680. O teste de geometria conferiu 7.007 vértices nas emendas.
- **Paredes e pisos.** A oclusão nativa usa 122 caixas dentro dos sólidos opacos da arquitetura. O gerador recua cada face 1,7 cm. Vãos, portas móveis e cortinas ficam de fora. Assim a passagem atrás da estante pode abrir sem uma barreira invisível. [Preparação da geometria](../tools/StructuralBake.gd)
- **Porta da frente.** Antes de abrir a porta, o jogo já mostra o exterior. No interior, o cenário do lado de fora só é ocultado se uma mesma parede cobrir a abertura inteira a partir da posição do olho. Na dúvida, mantém o quintal. Virar a cabeça junto à porta não corta a sombra de uma árvore. A varredura examinou 6.465 posições em três alturas, com até nove raios de controle por amostra. Em 9.415 das 19.395 amostras a regra permitiu ocultar o quintal. Nenhuma das 2.025 amostras com vista para fora teve o quintal ocultado. [Regra de visibilidade](../scripts/EntrySight.gd) e [teste da soleira](../tests/EntryView.gd)
- **Sombras.** Para madeira, metal e reboco opacos, o gerador reúne as faces por região e orientação de descarte para reduzir chamadas por material. Conferimos os 86 conjuntos de profundidade, com 420.106 faces, contra a geometria original. Eles preservam posições e normais para o deslocamento das sombras. Tecidos recortados, transparências, deformações e materiais especiais mantêm as superfícies próprias. Uma luz ainda pode receber a sombra de algo atrás do jogador.
- **Reflexos.** As câmeras das poças da estrada e da varanda compartilham uma imagem por altura. Antes de atualizar, o jogo confere a extensão de cada poça contra os planos da câmera. O espelho também usa a extensão da superfície. Isso evita desligar o reflexo quando só uma borda aparece. [Teste do retângulo](../scripts/ReflectorBounds.gd)
- **À distância.** Os cinco modelos de árvore têm 19 níveis adicionais de índices ao todo. Reduzimos o número de lados de alguns galhos sem remover o tronco, as folhas, as pontas ou o encaixe com o galho anterior. A seleção usa o tamanho projetado e leva em conta a maior escala de cada lote. No último nível, a madeira de cada modelo passa de 1.152 para 732, 992 para 648, 960 para 588, 992 para 648 e 992 para 612 triângulos. [Geração das árvores](../tools/Landscape.gd)

**Opções → Detalhe à distância** afeta a câmera principal, os dois planos de poças e o espelho. **Automático** usa o limiar de 1 pixel do Godot. É um critério de seleção geométrica, sem garantia de diferença máxima de cor. **Máximo** usa limiar zero e conserva os índices originais a qualquer distância. O descarte de superfícies ocultas continua ativo nos dois modos. Movimentação, colisões, som e perseguição continuam independentes da visibilidade.

## Repetir o ensaio

Use o projeto importado no Godot 4.8 estável. Em uma janela do PowerShell na pasta do projeto, ajuste o caminho do executável abaixo. O teste precisa de uma janela Vulkan. A janela inicial mede 1.152 × 648 e o argumento `hd` muda a área capturada para 1.920 × 1.080. Os diretórios de saída ficam fora do projeto.

```powershell
$Godot = "C:\Godot\Godot_v4.8-stable_win64_console.exe"
$Raiz = Join-Path $env:TEMP ("Ecos-" + [guid]::NewGuid().ToString("N"))
$Referencia = Join-Path $Raiz "referencia"
$Maximo = Join-Path $Raiz "maximo"
$Automatico = Join-Path $Raiz "automatico"
New-Item -ItemType Directory -Path $Referencia,$Maximo,$Automatico -Force | Out-Null
$Comum = @("--path", ".", "--windowed", "--resolution", "1152x648", "--rendering-driver", "vulkan", "--disable-vsync", "--audio-driver", "Dummy", "--fixed-fps", "60", "--script", "res://tests/RenderCensus.gd", "--")
& $Godot @Comum $Referencia all hd reference
if ($LASTEXITCODE -ne 0) { throw "Falha na referência" }
& $Godot @Comum $Maximo all hd no_lod
if ($LASTEXITCODE -ne 0) { throw "Falha no modo Máximo" }
& $Godot @Comum $Automatico all hd
if ($LASTEXITCODE -ne 0) { throw "Falha no modo Automático" }
python tests/compare_render.py $Referencia $Maximo $Automatico
```

Cada pasta deve conter onze PNGs e um `work.json`. Para medir as diferenças RGB, use Python 3.9 ou superior com Pillow e execute `python tests/compare_render.py $Referencia $Maximo $Automatico --images`. A média usa o valor absoluto de cada diferença nos três canais de 8 bits. Um pixel entra na coluna acima de 6 se pelo menos um dos canais variar mais de seis unidades.

Para refazer apenas as somas com os dados desta publicação, use `python tests/compare_render.py docs/medicoes/referencia docs/medicoes/maximo docs/medicoes/automatico`. O [roteiro](../tests/RenderCensus.gd) contém as posições e os alvos. Os três ensaios usam a mesma ordem, as mesmas portas, sementes fixas para a chuva, relógio fixo e dois quadros de estabilização depois de cada posicionamento. Os arquivos `work.json` guardam, para o passe visível e o de sombras, o número de objetos, primitivas e chamadas, nessa ordem.
