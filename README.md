# JOGO-TERROR
Jogo de terror psicológico focado em exploração, suspense e sobrevivência. Atualmente em desenvolvimento.

## Ecos de Santa Mônica
### Ato I · A Volta para Casa

[**Baixar o jogo para Windows x64 · 145,6 MB**](https://media.githubusercontent.com/media/synisterxz/JOGO-TERROR/windows-v1.2.1/Ecos-Windows-x64.zip) · [Atualizar uma cópia antiga · 29,8 MB](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/Atualizar-Ecos.zip) · [Ver a versão 1.2.1](https://github.com/synisterxz/JOGO-TERROR/releases/tag/v1.2.1)

Baixe **Ecos-Windows-x64.zip** pelo primeiro link. Extraia tudo em uma pasta nova, entre em `Ecos-1.2.1` e abra **Ecos.exe**. O jogo roda offline no Windows 10 ou 11 de 64 bits com suporte a Vulkan. O pacote já inclui o motor e os recursos. Se você guardou as quatro partes antigas, o [atualizador](tools/update/README.md) consegue usá-las para montar uma nova cópia.

A [branch de distribuição no GitHub](https://github.com/synisterxz/JOGO-TERROR/tree/windows-v1.2.1) reúne os arquivos para jogadores. Confira os [resumos SHA-256](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/SHA256.txt) se quiser verificar o download.

![A casa da família vista da estrada, sob a chuva, no menu do jogo](.github/previa/Menu.png)

Vinte anos depois do desaparecimento de Clara, Lucas recebe uma fita de doze segundos. Ele reconhece o barulho da chuva no telhado da casa onde cresceu. Então escuta a voz da irmã.

Investigue o sítio em primeira pessoa, examine os dois lados das cartas e restaure as gravações. Este ato começa na estrada e termina no térreo da casa. O andar de cima e o porão permanecem fechados.

[Guia de controles](LEIA-ME.md) · [Vídeo de gameplay](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/Gameplay-1.2.1.mp4) · [Caderno de Lucas em PDF](https://github.com/synisterxz/JOGO-TERROR/raw/refs/heads/windows-v1.2.1/Caderno-de-Lucas.pdf)

### No caderno de Lucas

Abra o mapa com **M**. O botão direito fixa um alfinete dourado na folha. Use **G** para reencontrá-lo. O mapa do sítio e a planta da casa guardam marcas independentes. A trilha vermelha continua seguindo a pista selecionada.

![Mapa topográfico do sítio com curvas de nível, trilha e alfinete do jogador](.github/previa/Alfinete.png)

![Planta do térreo com portas, mobiliário, posição de Lucas e marca pessoal](.github/previa/Planta.png)

Use **Tab** e **2** para ver as cartas. A fita vermelha identifica os versos por ler. **N** abre o próximo, **F** vira o papel e **V** amplia o texto. O jogo guarda o que você já leu.

![Arquivo de cartas, com marcas nos versos por ler e a carta de Helena aberta](.github/previa/Cartas.png)

### Som e conforto

A composição original **Chave de casa** toca na abertura. Em **Opções**, ajuste o volume da música separadamente. O jogo contém clarões de tempestade e sons repentinos. É possível reduzir os clarões, desligar o movimento de câmera e ajustar o brilho. Interface em português e inglês.

### Abrir o projeto

1. Clone este repositório ou baixe o [projeto Godot completo da versão 1.2.1](https://github.com/synisterxz/JOGO-TERROR/archive/refs/tags/v1.2.1.zip) e extraia tudo.
2. Importe `project.godot` no **Godot 4.8 Standard**. Aguarde o fim da primeira importação.
3. Pressione **F5** para jogar. Para exportar, instale os modelos oficiais da mesma versão e use a predefinição **Windows Desktop**.

O projeto usa GDScript, Forward+ e Vulkan. As cenas, os modelos 3D, os materiais, as texturas, os shaders, as ilustrações, as fontes, a música, as vozes e os efeitos estão versionados aqui. A pasta `tools/masters` guarda os originais utilizados pelas ferramentas de produção. O jogo dispensa downloads de recursos na primeira execução.

[Guia Godot e exportação](Guia-Godot.md) · [Testes e limites](docs/TESTING.md) · [Relação com a v1](docs/PORT.md) · [Áudio](docs/AUDIO.md) · [Créditos das gravações](assets/audio/CREDITS.txt) · [Licenças do motor](assets/licenses/) · [Fontes](assets/fonts/)
