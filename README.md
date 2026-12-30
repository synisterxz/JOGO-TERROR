# Ecos de Santa Mônica
## Ato I · A Volta para Casa · 1.3.0

[**Baixar o jogo para Windows x64 · ZIP único de 146,5 MB**](https://media.githubusercontent.com/media/synisterxz/JOGO-TERROR/windows-v1.3.0/Ecos-Windows-x64.zip) · [Atualizar uma cópia antiga · 30,9 MB](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.3.0/Atualizar-Ecos.zip) · [Ver 29 segundos de jogo](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.3.0/Gameplay-1.3.0.mp4)

Extraia **Ecos-Windows-x64.zip** em uma pasta nova e abra **`Ecos-1.3.0\Ecos.exe`**. O jogo roda offline no Windows 10 ou 11 de 64 bits com suporte a Vulkan. O pacote inclui o motor e todos os recursos. Deixe as correções de menu das primeiras versões fora dessa pasta.

Quem já tem o jogo pode usar o [atualizador local](tools/update/README.md). Ele também aceita as quatro partes antigas juntas. Selecione a primeira, com final `.001`. Para retomar o progresso, use **Continuar**. Para jogar a nova chegada desde o começo, guarde uma cópia da partida antes de escolher **Novo jogo**.

[Versão 1.3.0](https://github.com/synisterxz/JOGO-TERROR/releases/tag/v1.3.0) · [Todos os downloads](https://github.com/synisterxz/JOGO-TERROR/tree/windows-v1.3.0) · [Verificação SHA-256](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.3.0/SHA256.txt) · [Guia de controles](LEIA-ME.md)

![A casa da família vista da alameda, com árvores na neblina e luz na janela de Clara](.github/previa/Alameda.jpg)

Vinte anos depois do desaparecimento de Clara, Lucas recebe uma fita de doze segundos. Ele reconhece o barulho da chuva no telhado da casa onde cresceu. Então escuta a voz da irmã.

## Primeiro, a casa

Contorne o tronco pela esquerda e procure o diário na guarita. Os carimbos do carteiro guardam o segredo do portão. De lá, siga a luz na janela até a varanda. O rádio do carro é opcional e rende uma bússola.

No térreo, procure as alturas riscadas no batente, o relógio parado e um bilhete no livro vermelho. Helena deixou pistas sobre três peças que faltam no guincho do poço. Solte o ferrolho da porta da frente com **E** e volte ao quintal. A passagem fica livre nos dois sentidos.

![Mapa do sítio com o ponto de ônibus marcado, as peças do guincho e a trilha até o objetivo](.github/previa/Pecas.png)

- **M** abre o mapa. Na busca pelas peças, **1**, **2** e **3** escolhem entre capela, lavanderia e ponto de ônibus. **A / D** percorrem os achados e **X** retoma a pista principal.
- **Botão direito** fixa uma marca pessoal. **G** volta à marca. O sítio e a planta do térreo guardam um alfinete cada.
- **I** abre os pertences. Examine os itens para descobrir onde usá-los ou que história Lucas associa a eles. **Q** relembra o próximo passo durante a caminhada.
- Em **Tab → Cartas**, **N** abre o próximo verso por ler. **F** vira o papel e **V** amplia a escrita.

| Os pertences de Lucas | Uma carta de Helena |
|---|---|
| ![Inventário e ficha da roldana de latão](.github/previa/Inventario.png) | ![Carta aberta e índice do arquivo](.github/previa/Cartas.png) |

## Ferramentas e lembranças

Mova as contas do ábaco, ordene as amostras de chuva e acione a alavanca da bomba. Cada mecanismo entrega uma peça ou uma pista. Arraste os objetos com o mouse ou use as setas e **E**. **Z** desfaz o movimento, **H** dá uma dica e **Enter** confere a solução.

| Ábaco da escola | Amostras do pluviômetro |
|---|---|
| ![Contas nas três fileiras do ábaco](.github/previa/Abaco.jpg) | ![Amostra fora do suporte durante a ordenação](.github/previa/Pluviometro.jpg) |
| **Bomba da cisterna** | **Manivela do poço** |
| ![Alavanca, manômetro e volante da válvula](.github/previa/Bomba.jpg) | ![Giro da manivela para tensionar a corda](.github/previa/Manivela.jpg) |

As 14 gravações podem ser restauradas no caderno a qualquer momento depois da coleta. O ato termina no térreo. Após o encerramento, é possível continuar explorando a casa e o sítio. O andar superior e o porão permanecem fechados.

## Som e conforto

O jogo contém clarões de tempestade e sons repentinos. Em **Opções**, reduza os clarões, desligue o movimento da câmera ou ajuste brilho, volume e música. O tema original **Chave de casa** tem controle de volume próprio. A interface está disponível em português e inglês.

## Abrir o projeto

1. Clone este repositório ou baixe o [projeto Godot completo da versão 1.3.0](https://github.com/synisterxz/JOGO-TERROR/archive/refs/tags/v1.3.0.zip) e extraia tudo.
2. Importe `project.godot` no **Godot 4.8 Standard**. Aguarde o fim da importação.
3. Pressione **F5** para jogar. Para exportar, instale os modelos oficiais da mesma versão e use a predefinição **Windows Desktop**.

O projeto usa GDScript, Forward+ e Vulkan. As cenas, os modelos 3D, os materiais, as texturas, os shaders, as ilustrações, as fontes, a música, as vozes e os efeitos estão versionados aqui. A pasta `tools/masters` guarda os originais utilizados pelas ferramentas de produção. O jogo dispensa downloads de recursos na primeira execução.

[Guia Godot e exportação](Guia-Godot.md) · [Testes e limites](docs/TESTING.md) · [Relação com a v1](docs/PORT.md) · [Áudio](docs/AUDIO.md) · [Créditos das gravações](assets/audio/CREDITS.txt) · [Licenças do motor](assets/licenses/) · [Fontes](assets/fonts/)
