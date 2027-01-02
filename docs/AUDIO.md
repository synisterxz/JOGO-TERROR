# Som do sítio

O jogo já traz todos os sons. A instalação no Windows e a primeira importação do projeto dispensam o gerador. Para ouvir a gravação inicial, abra o caderno com Tab, selecione **Fita sem remetente** e pressione **L**.

## Edição distribuída

Os sons do cenário incluem gravações em domínio público e CC0, efeitos produzidos para este jogo, edição de campo e síntese. A voz ficcional de Clara em português foi criada com OpenAI Sound. A mesma voz é usada na fita anônima e no eco do poço. O catálogo e os créditos das gravações estão em [CREDITS.txt](../assets/audio/CREDITS.txt).

## Chave de casa

O tema instrumental do menu foi criado para o jogo com OpenAI Sound. O piano e as cordas acompanham a chuva da tela de chegada. O arquivo de origem estéreo está em `tools/masters/chave-de-casa.wav`, com 54 segundos a 48 kHz. A cópia de jogo em `assets/music/chave-de-casa.ogg` ganhou 12 dB, uma entrada curta e uma cauda suave. Há 1,55 s antes da primeira nota e 2,45 s após o final. O ciclo de 58 segundos deixa a chuva soar sozinha entre as repetições.

O controle **Música** regula o canal `Music` entre 0 e 100% e começa em 70%. O volume geral continua valendo para todos os canais. O tema de abertura termina na transição para a estrada. Ali começa a trilha da investigação.

O arquivo `cassette.wav` tem exatamente 12 segundos, 576.000 amostras mono de 16 bits a 48 kHz. Há chuva sobre zinco, três batidas na madeira e a voz de Clara. O texto aparece também no caderno. Os 14 rolos de campo têm seis trechos cada. Somados, os rolos têm 5.476.800 amostras a 24 kHz, ou 228,2 segundos.

## Lastro

A composição instrumental de tensão foi criada para o jogo com OpenAI Sound. O original `tools/masters/night/lastros.wav` tem 78 segundos em estéreo, 16 bits e 48 kHz. O piano preparado, o registro grave das cordas e os ruídos de vidro ficam em primeiro plano na exploração. O pulso acelera a sensação de perigo quando uma criatura se aproxima.

| Arquivo em `assets/music` | Uso | Duração |
|---|---|---|
| `chave-de-casa.ogg` | Tela de chegada | 58 s |
| `lastro.ogg` | Exploração | 42,353 s |
| `lastro_perseguicao.ogg` | Perseguição | 28,235 s |

Os dois ciclos de Lastro tocam em paralelo no canal `Music`. Dois ciclos longos duram o mesmo que três curtos. `Nocturne.gd` usa uma transição de potência constante conforme o perigo, reage aos disparos, abaixa a música em 12,5 dB nas falas e reserva pausas para ruídos da casa. O menu de pausa e o caderno suspendem essas fontes. O controle **Música** regula as três faixas.

`tools/audio/night_score.py` usa os sete arquivos de origem em `tools/masters/night/`. Para refazer apenas esse material em uma cópia do projeto, use Python com NumPy e SciPy e instale FFmpeg com suporte a Vorbis. Execute `python tools/audio/night_score.py` e reimporte o projeto. O processo grava os dois ciclos e nove efeitos mono a 48 kHz. Os disparos recebem reflexos breves, as duas criaturas têm respirações distintas, as pancadas são espaciais e a quebra de máscara tem um efeito próprio.

## O Ferrolho

O chaveiro acompanha a posição do perseguidor. Respiração, grito, corrente e mola variam conforme a ação. O obturador de Lucas sinaliza o pulso defensivo mesmo com clarões reduzidos. Os efeitos da casa usam o barramento House. O disparo do obturador usa SFX.

Quatro gravações originais do Sound estão em `tools/masters/lock/`. Para gerar os cinco efeitos mono a partir delas, execute `python tools/audio/lock.py` com NumPy e SciPy e reimporte no Godot. O procedimento substitui os cortes correspondentes. A música continua sendo Lastro.

## Linha Morta

As chamadas de Clara têm 8,61 s e 10,46 s. A gravação no fone usa o canal `SFX` e mantém a fala inteligível mesmo ao olhar para outra direção. A campainha e o gancho vêm da posição do telefone. Sons da criatura, primeiro impacto e repiques da moeda são espaciais. A pausa congela a cena e os tempos das legendas. A música de perseguição recua durante a fala.

Abra o inventário com **I** e escolha a moeda de Clara. A tecla **L** reproduz uma ligação já ouvida ou interrompe a reprodução. Com as duas chamadas disponíveis, use **F** para alternar. O caderno usa o relógio de reprodução do áudio para sincronizar o texto em português ou inglês, inclusive no modo de leitura ampliada. A gravação é a mesma ouvida na casa. A cena fica pausada e a Escuta não recebe um novo estímulo.

Em `tools/masters/line/` estão as gravações de origem feitas com OpenAI Sound. `distant.wav` contém as duas falas da mesma voz brasileira ficcional de Clara. `bell.wav` fornece o telefone, `nickel.wav` a moeda e `veil.wav` a Escuta. Para gerar os dez efeitos mono a 48 kHz em uma cópia do projeto, use `python tools/audio/line.py` com NumPy e SciPy e reimporte no Godot. O gerador de ensaio `generate_audio.py` produz sinais de teste para esses mesmos nomes.

## Em jogo

O Godot 4.8 usa um processo de mistura de áudio que pode continuar lendo os parâmetros de uma voz depois que a cena já avançou para o quadro seguinte. `AudioManager.gd` sincroniza as trocas com o driver em `process_frame`, inclusive com o caderno aberto. Durante o bloqueio curto, atualiza somente os parâmetros escalares dos três reverberadores quando há mudança de ambiente. Inicialização de sons, troca de arquivos e controle de volume ficam fora desse trecho.

Para exercitar a troca de ambiente, rode `godot --headless --fixed-fps 60 --script tests/AudioLoad.gd`. O teste silencia a saída principal, ocupa as 32 fontes, faz 48 trocas de ambiente, pausa e retoma 24 vezes e recria o banco três vezes. Confere os parâmetros dos canais e o encerramento dos sons. Não acessa a partida.

`scripts/AudioManager.gd` pertence ao nó `AudioManager` em `Exterior.tscn`. O ouvinte acompanha `Player/CameraJuice/Camera3D/Ears`. Cada disparo de `at()` nasce em um ponto do mundo com ganho aleatório entre −1,6 e +1,2 dB sobre a base. A variação padrão de altura é ±6,4%, ajustável por efeito. Os passos evitam repetir a mesma variante consecutivamente. A reprodução de uma fala ou montagem pelo caderno conserva a velocidade.

O banco reutiliza até 32 fontes 3D para efeitos curtos. Os fundos de chuva, vento e telhado se misturam por volume. A goteira na pia da cozinha, o rádio, o motor, a cadeira e a televisão usam posição e distância quando ativos. O som da escada percorre uma trajetória ascendente.

| Ambiente | Tamanho | Absorção | Mistura base | Pré-atraso |
|---|---:|---:|---:|---:|
| Exterior | 0,72 | 0,85 | 0,095 | 56 ms |
| Guarita e galpão | 0,22 | 0,88 | 0,16 | 8 ms |
| Térreo | 0,41 | 0,47 | 0,23 | 12,5 ms |
| Porão, perfil reservado | 0,84 | 0,38 | 0,36 | 27 ms |

Ambience aplica 0,52 da mistura base, SFX aplica 1 e House aplica 1,19. O batimento tem o bus Heartbeat. Todos enviam para Master. Ajuste o valor inicial em `default_bus_layout.tres` e as transições em `ROOMS` e `_apply_reverb()`.

## Recriar sons de teste

O gerador funciona com Python 3.10 ou mais recente. Os comandos usam o inicializador `py` do Windows e partem da raiz do projeto.

```powershell
py -3 -m pip install numpy scipy
py -3 .\generate_audio.py
```

O modo padrão completa arquivos ausentes sob `assets/audio/`. Para testar tudo de forma isolada, use uma pasta irmã do projeto.

```powershell
py -3 .\generate_audio.py --output ..\BancoDeTeste
py -3 .\generate_audio.py --output ..\BancoDeTeste --force
```

`--force` substitui arquivos na saída alternativa. O script rejeita essa opção quando a saída é o banco distribuído. Se houver FFmpeg no PATH, são criadas também versões Ogg Vorbis dos sete loops de teste. Sem FFmpeg, o Godot consegue repetir os WAV. Reimporte os novos arquivos antes de exportar o jogo.

O gerador isolado traz uma cópia do catálogo e pode iniciar em uma pasta vazia. Em um projeto existente, preserva o catálogo editado. A síntese local fornece sinais de ensaio inclusive para os canais de voz. Para recuperar a interpretação falada e as gravações de campo originais, use os arquivos do projeto completo.

## Preservar os cortes

Em `assets/audio/reels/index.json`, cada unidade representa 0,1 s ou 2.400 amostras a 24 kHz. Cada WAV de rolo deve ser mono PCM16 a 24 kHz. No importador do Godot use **Compress → Mode = Disabled**, sem normalizar, aparar, repetir nem reamostrar. `ReelArchive.gd` corta em amostras inteiras, inverte a ordem das amostras em blocos de 16 bits e monta um AudioStreamWAV. `tests/Tapes.gd` compara a reconstrução completa, amostra por amostra.

## Arquivos exatos

Os caminhos abaixo são relativos a `res://assets/audio/`. Há 84 sons principais e 14 rolos. As três faixas musicais estão na pasta `assets/music/`.

```text
bell.wav
bird.wav
bolt.wav
break_mask.wav
breaker.wav
breath.wav
cassette.wav
chair_creak.wav
chair_drag.wav
clara_bells.wav
clara_eyes.wav
clara_record.wav
clara_train.wav
concrete.wav
crow_caw.wav
door_creak.wav
door_slam.wav
drawer.wav
drip.wav
eject.wav
footstep_mud_01.wav
footstep_mud_02.wav
footstep_mud_03.wav
footstep_mud_04.wav
footstep_puddle_01.wav
footstep_puddle_02.wav
footstep_puddle_03.wav
footstep_puddle_04.wav
footstep_tile_01.wav
footstep_tile_02.wav
footstep_tile_03.wav
footstep_tile_04.wav
footstep_wood_01.wav
footstep_wood_02.wav
footstep_wood_03.wav
footstep_wood_04.wav
gate.wav
generator_loop.wav
generator_start.wav
heartbeat.wav
hound_cry.wav
hound_growl.wav
house_groan.wav
keeper_cry.wav
keeper_inhale.wav
knock.wav
knock_deep.wav
line_call.wav
line_hook.wav
line_reply.wav
line_ring.wav
paper.wav
rack.wav
radio_loop.wav
rain_indoors_muffled.ogg
rain_loop.ogg
rattle.wav
reels/beacon.wav
reels/bridge.wav
reels/camp.wav
reels/cross.wav
reels/glass.wav
reels/hive.wav
reels/kiln.wav
reels/mill.wav
reels/pier.wav
reels/pump.wav
reels/rain.wav
reels/school.wav
reels/station.wav
reels/wreck.wav
reload.wav
report.wav
roof_loop.ogg
scratch.wav
switch.wav
thunder_distant.wav
tin_rain.wav
shutter.wav
token_flick.wav
token_land.wav
token_skip.wav
train.wav
tv_static.wav
tv_switch.wav
upstairs.wav
veil_cry.wav
veil_drag.wav
veil_listen.wav
ward_breath.wav
ward_chain.wav
ward_chime.wav
ward_cry.wav
water_drip.wav
well_echo.wav
well_voice.wav
wind_loop.ogg
wing.wav
```
