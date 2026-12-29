# Ecos de Santa Mônica
## Ato I · A Volta para Casa · Versão 1.2.0

Lucas Mendes restaura fitas de áudio. Vinte anos depois do desaparecimento de Clara, chega pelo correio uma fita de doze segundos. Chove num telhado de zinco. Alguém bate na madeira. Lucas volta ao sítio.

### Se você tem a versão antiga

1. Extraia o ZIP da atualização em uma pasta nova. Faça isso antes de abrir **Atualizar.exe**. Reserve 300 MB livres para a nova cópia.
2. Na janela de seleção, escolha **Echoes.exe** ou **Ecos.exe** do jogo anterior. Se tiver os quatro arquivos **Ecos.zip.001** a **Ecos.zip.004**, mantenha-os juntos e selecione a **.001**. A atualização geral também aceita as partes da edição 1.0.1 e os arquivos originais do Ato I 1.1. A atualização menor, identificada como 1.1, exige o Ato I 1.1.
3. Aguarde a confirmação. Ao lado de **Atualizar.exe**, entre na nova pasta **Ecos-1.2** e abra **Ecos.exe**. Em **Opções**, confira **VERSÃO 1.2.0** na parte inferior.
4. O atualizador funciona offline, verifica os dados, preserva o executável anterior e dispensa os ajustes manuais da tela inicial. Você pode continuar um salvamento do Ato I 1.1. Para repetir a atualização, extraia o ZIP em outra pasta vazia.

### Se você baixou o jogo completo para Windows

1. Use o **ZIP completo do Windows** ou baixe **todas as partes do Windows** para a mesma pasta. A numeração termina em `.001`, `.002` e assim por diante. Não misture as partes da versão anterior nem as do projeto Godot.
2. No ZIP completo, clique com o botão direito e escolha **Extrair tudo**. Se baixou em partes, use o [7-Zip](https://www.7-zip.org/) para **extrair só o arquivo terminado em .001**. O programa lê as outras partes automaticamente.
3. Escolha uma pasta nova. Entre em `Ecos-1.2` e abra **Ecos.exe**. O jogo inteiro está no executável. Deixe `AjustarMenu.gd` e `override.cfg` da versão antiga fora dessa pasta.
4. O menu abre sobre uma casa iluminada sob a chuva. Escolha **Iniciar jogo**. Se já houver uma partida, escolha **Continuar** ou confirme **Novo jogo**.

Use Windows 10 ou 11 de 64 bits e uma placa com suporte ao Vulkan do Godot Forward+. Atualize o driver pelo fabricante da placa. A distribuição de teste é independente, sem instalação do Godot, sem conexão obrigatória e sem assinatura digital. Guarde espaço para o pacote, o executável extraído e o cache de shaders. A primeira carga pode demorar.

**Atenção a clarões e sons súbitos.** Em Opções, reduza os clarões, desligue o movimento de câmera ou ajuste o volume e o brilho antes de iniciar. Desativar os reflexos planares das poças também diminui o custo do espelho. A cena do espelho continua disponível.

### Comece pela estrada

Acenda a lanterna. Aproxime-se da traseira do carro e mire no envelope. Quando aparecer **E**, examine o envelope. O rádio fica na lateral do carro. Consulte a pista com **M** se perder a trilha. Para contornar a árvore, siga pela esquerda.

| Ação | Teclas |
|---|---|
| Andar e olhar | W A S D e mouse |
| Correr ou agachar | Segure Shift ou segure Ctrl / C |
| Examinar, abrir ou recolher | E |
| Lanterna e troca de pilha | F e R |
| Anotações e inventário | Tab, depois clique na aba desejada |
| Filtrar tudo, cartas, fitas e fotos | 1, 2, 3, 4 no caderno |
| Virar correspondência e ampliar a leitura | F e V no documento |
| Mapa, escolher fita e voltar à pista principal | M, A / D e X |
| Ampliar ou reduzir o mapa | Roda do mouse ou + e − |
| Deslocar o mapa ampliado | Arraste com o mouse ou use as setas |
| Localizar Lucas e voltar à vista completa | C e 0 no mapa |
| Mostrar ou ocultar a trilha do sítio | T no mapa |
| Voltar à bancada a partir das anotações ou do mapa | B |
| Pausa e retorno | Esc ou P |
| Alternar tela cheia | F11 |

Sem pilhas de reserva, use **R** com a carga baixa para recuperar energia pelo dínamo. Se a lanterna já apagou, ligue-a de novo com **F**.

### Dentro do caderno

- Experimente **E** no envelope atrás do carro. Use **F** para virar o papel ou clique na peça. Cada uma das oito correspondências tem uma mensagem no verso. Você pode consultá-las de novo com **Tab** e **2**.
- **V** troca a página manuscrita por texto maior de alto contraste. Use **F** para mudar de lado mesmo durante a leitura ampliada. **Esc** volta à página normal e outro **Esc** guarda o caderno.
- No sítio, o rastro vermelho acompanha os caminhos da propriedade até o destino. O portão limita as rotas disponíveis. A distância indicada é em linha reta. Na casa, a planta destaca o cômodo atual, os móveis e os acessos trancados.
- Para rever uma foto restaurada ou uma gravação, use **Tab** e escolha a respectiva aba. Os itens guardados no inventário também abrem seus registros.

### Na bancada

- Use o mouse ou as setas. **E** e **Espaço** acionam a peça. O botão direito ou **Shift + E** faz o movimento inverso quando disponível. Nos painéis com etiquetas, selecione duas da mesma coluna.
- **Enter** confere o resultado. **Z** desfaz, **R** reinicia e **H** percorre as dicas. No caderno, **V** amplia uma foto restaurada. As montagens incompletas ficam salvas.
- Nas anotações de uma fita, **R** abre a restauração. Troque dois trechos, use **F** para inverter um deles, **T** para ouvi-lo isolado e **L** para reproduzir a montagem. Depois de restaurar, a fita ganha uma lembrança.
- No mapa, clique no número de uma fita ou use **A / D** para marcar as que já pode alcançar. O círculo indica o destino. A seta clara mostra sua posição e direção. A distância é em linha reta.
- **Ao cruzar a porta da frente, o caminho para o exterior se fecha.** Recolha antes as fitas que quiser guardar. É possível restaurá-las no térreo e continuar explorando a casa após a tela de fim do ato.

### Progresso e suporte

O jogo salva automaticamente ao progredir, nas pausas e em intervalos regulares. Para sair, termine a cena em andamento, pause e escolha **Menu principal**. Há um ponto de retomada e uma cópia anterior. O tempo de cada trecho aparece ao fim do ato. O andar de cima, o porão e a saída dos fundos permanecem fechados.

No Explorador de Arquivos, cole `%APPDATA%\Godot\app_userdata\Echoes of Santa Mônica`. O arquivo `santa-monica-act1.json` guarda a partida. O arquivo `santa-monica-act1.previous` é a cópia anterior. As preferências estão em `preferences.cfg` e os registros de erro em `logs\godot.log`. Faça uma cópia da pasta antes de recomeçar se quiser manter o progresso anterior.

Se o fundo parecer cinza, confira se abriu **Ecos.exe**, versão **1.2.0.0**, na nova pasta extraída. Use **F11** uma vez para conferir a janela. Se o arquivo não iniciar, verifique a integridade do pacote e a compatibilidade com Vulkan. Não é necessário desativar as proteções do Windows.

A edição preserva as duas artes de chegada e as três famílias tipográficas da v1. Caveat e Courier Prime dão voz às cartas e às fichas de arquivo. O álbum e as gravuras são ilustrações ficcionais criadas para este projeto. A voz de Clara foi criada em português com OpenAI Sound. Consulte as licenças do Godot, das fontes e os créditos das gravações que acompanham o jogo.
