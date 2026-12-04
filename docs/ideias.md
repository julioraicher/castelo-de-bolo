# Ideias para futuras atualizações

Lista viva. Qualquer frente anota aqui; o Julio escolhe o que sobe de nível.
**A** = próxima rodada · **B** = depois · **C** = talvez. Ao virar trabalho,
a ideia sai daqui e entra no ROADMAP/CHANGELOG.

## A — próxima
- **Heróis raros, sobras** (Ciclo 2.23 entrou na main; clipes feitos no 2.23b):
  ícone de estrela por cima do herói em campo, contador de shikigami no HUD, e reequilibrar depois do playtest
  (`HEROIS=1 tools/sonda_equilibrio.sh`).
- **Casinhas 2.0, sobras** (Ciclo 2.21): planta do pátio no placar [Tab] (quiz 5D,
  ficou só o minimapa) e ajustar Sohei/Kusarigama depois
  do playtest (`tools/sonda_equilibrio.sh`).
- **Revisão geral 2026-11-06** (pasta do projeto: `revisao/revisao-geral-2026-11-06.md` +
  `revisao/01-revisao-geral.jpg`): máscara quase nunca chega (1 ponto em 8 partidas),
  Samurai K/D 0,42, madeira trava depois da 1ª oficina, bots lançam catapulta demais,
  telhados escondem a briga, textos se sobrepõem no mundo, time pinta o corpo todo
  (classe pouco legível). Feitos no 2.10: 1, 2, 3, 4, 6, 9. Item 5 em thread própria;
  item 7 com prancha esperando pitaco; abertos: 8, 10, 11, 12.
- As ideias de cenário abaixo seguem o estilo pintado e o tom sombrio do
  Ciclo 2.2 (`docs/direcao-ciclo-2.2.md`).
- **Peças do Rio das Lanternas**: prancha `cenario/06-pecas-rio.png`; o Julio
  diz por número o que detalhar mais, trocar ou repetir.
- **Leva 2 de peças**: prancha `cenario/07-leva2-pecas.png` (templo, casa de chá,
  forja, dojo, barco, ponte de corda, moradores, fundos das casas).
- **Leva 3** (próximas): cemitério de lanternas, estábulo, mercado de peixe,
  casa de banho (onsen com vapor), santuário de raposas com fileira de torii.
- **Moradores com animação leve** (balançar, varrer) e reação à briga (fugir).
- **Capturas raras**: bots quase não levam a máscara até o fim (frente Jogabilidade).
  Rodada 16: média ~2 pontos em 5 min. Se ainda faltar: renascer em ondas,
  Hora do Caos.
- **Navegação do Rio** (frente Cenário): pontos onde bots ficam presos, ex.
  (-15, 12), (9, -6), (-9, -12), (-12, 21) e alvos no pedestal "inalcançáveis".
- **Ajuste dos poderes novos** depois do teste do Julio (dano, raio, recarga).

- **Sensação de porrada, sobras** (o 2.26 fez rastro na barra, borda do golpe forte,
  guarda que quebra e respingo de tinta; o 2.25 fez o multikill): som em camadas por
  golpe (assobio + baque + estalo) e um som por arma; hoje é um "hit" só com tom variando.
- **Escolhas do quiz de 2026-12-04** (thread "Escolher as próximas ideias do jogo";
  lista completa na pasta do projeto, `direcao/proximas-ideias-2026-12-04.md`):
  próxima rodada = **"Ritmo e porrada no ouvido"** (som em camadas por golpe, um som
  por arma, som de abertura do super por personagem, Hora do Caos completa com
  música acelerando no fim); a revisão que falta (3d, 3f, 3g) entra intercalada,
  um lote entre cada rodada de feature; rumo grande seguinte = **segundo mapa**
  (Bambuzal de Três Trilhas, com as peças do Rio).
- **Replay + Desafio do dia** (ideia nova, 2026-12-04): o lockstep já grava a
  partida inteira como comandos (KB por partida). Rever partidas, salvar momentos e
  um "Desafio do dia" com a mesma semente para todo mundo + recorde local.
  Combina com a onda de jogos para compartilhar momentos com amigos. ~0,8-1,2 M tokens.
- **Bots com nome e rival** (ideia nova, 2026-12-04): nomes ninja gerados pela
  semente; o bot que te derrubou 2× seguidas vira "RIVAL" com marca em cima, e
  derrubar ele dá o letreiro "RIVAL CAIU!". História em cada partida. ~150-250 mil.
- **Tela de fim com destaques** (ideia nova, 2026-12-04): além do placar, 3 cartões
  ("melhor porrada", "mais resgates", "mais madeira"), estilo Battlefield, lendo o
  placar do Tab que já existe. ~200-300 mil.

## B — depois

- **Multiplayer, próximos passos** (Ciclo 2.28, 2026-11-13): (1) **rollback**
  (prever o próprio comando e corrigir depois, tira o atraso do dash online;
  exige salvar/restaurar o estado inteiro, caro); (2) **retransmissão pela Steam**
  (Steam Networking: conecta sem abrir porta nem Radmin, junto com o lançamento
  na Steam); (3) anfitrião que cai passa a sala para outro em vez de acabar;
  (4) entrar no meio de uma partida já começada.
- **Assinaturas, próximos passos** (revisão do Ciclo 2.24, 2026-11-12): (1) o selo do R
  seguir o personagem enquanto o super dura, para todo mundo ver quem está em super;
  (2) o emblema (hanko) também ao lado das teclas Q/E/R no HUD e no placar do Tab;
  (3) um som curto de abertura por personagem (sino, flauta, pavio, rugido), hoje só
  alguns têm `som_super`. (O 4, dash com a peça do personagem, entrou no 2.34.)
- **Torreta: "na hora certa" devolve com mais força** (Julio, quiz 2026-11-06): hoje
  qualquer escudo virado devolve o virote (dano baixo na torreta). Ideia: escudo erguido
  na janela do contra-golpe devolve ×3 e dá Chi extra.
- **Construtor com luz própria** (revisão 2.9b): é a única classe sem peça que acende na
  cor do time (Samurai tem a katana, Ninja os shurikens, Kitsune os fogos). Sugestão:
  lanterna pendurada no cesto e martelo maior. Pede pitaco (princípio 13).
- **Construtor mais simples e menos classes** (Julio, 2026-10-31): talvez só o
  Construtor + 3 ou 4 classes. O Construtor faz quase tudo da economia (cortar,
  levar, upar casinhas), e cada casinha upada deixa guerreiros, arqueiros etc.
  mais fortes aos poucos ao longo da partida (progressão do time em vez de
  variações). Avaliar depois de jogar com o pátio novo e o tutorial.
- **Dividir `scripts/actors/unit.gd`** (~3.200 linhas; `game.gd` ~3.000) em partes:
  movimento, combate, animação/corpo, aura/poder. É o lote 3a da revisão completa
  de 2026-11-19 (pasta do projeto `revisao/revisao-completa-2026-11-19/`); a
  checagem é o mesmo SINC com a mesma semente antes e depois.
- **Bonecos mais leves** (frente Visual, medido na Rodada 19): cada boneco tem
  ~11 mil triângulos com o contorno (16 = ~180 mil por quadro). LOD simples
  (versão de menos polígonos de longe) e contorno desligado na qualidade Mínima.
- **Hora do Caos** (avaliado na Rodada 12, Jogabilidade): o relógio de 20 min e o
  último minuto com máscaras leves já existem (Ciclo 2.31). Falta o resto: nos 2
  últimos minutos, chi enche 2x, espíritos caem em dobro e a música acelera.
- **Gatilhos de poder** (avaliado na Rodada 12; o SUPER na tecla R, Ciclo 2.8, já
  cobre "poder carregado por feito"): segundo poder por variação,
  carregado por um feito (3 abates sem morrer, roubar a máscara, terminar uma
  obra) em vez do medidor. Mais complexo: 12 poderes novos + ícones; fazer
  depois de o Julio aprovar os poderes atuais.
- Outros mapas da prancha `cenario/03-ideias-de-mapa.png` (Bambuzal de Três
  Trilhas, Templo Central) usando as peças do Rio.
- Efeito de chão por clima: poças que refletem o neon, pétalas caindo, névoa baixa.
- Animação de vitória do time (todos comemoram em volta da máscara).
- Sons próprios por poder (shuriken, talismã, fogo-raposa, explosão de pólvora).

- **Personagens que ficaram de fora do Ciclo 2.23** (painel de 2026-11-11, o Julio
  não escolheu): Taiko do Trovão (batida no compasso), Kugutsu, o Titereiro
  (marionete que bate à frente), Tanuki (vira objeto do cenário), Rei Oni. Entram
  como herói futuro pondo o .tres em `herois` da classe base. Também de fora:
  baralho de caminhos, 5º bairro e Santuário dos Espíritos.

## C — talvez
- **Spotar inimigos no minimapa, estilo Battlefield** (Julio, 2026-10-31): marcar um
  inimigo (tecla ou ao acertar) e ele aparece no minimapa por alguns segundos para o
  time. O Julio ficou em dúvida se é boa ideia; por isso o minimapa (2.4o) não mostra
  inimigos. Gancho: `Minimapa._draw` em `scripts/ui/minimapa.gd`.
- **Ninja vs Cowboys** (Julio, 2026-10-31; antes anotado como "minhas vs
  cowboys"): mudança grande para o futuro (Fase 3), um mundo/time novo contra
  os ninjas. Por enquanto fica só ninja.
- Catapulta / arma de cerco construída pelo Construtor (Fase 2).
- Clima que muda durante a partida (a lua sobe, a névoa fecha).
- Modo treino com alvos para testar cada classe sozinho.

## Outros projetos (não cabem neste jogo)
- **Espionagem e hackers** (2026-10-29, quiz 2): drones, espionagem e hackers
  com visual "meio pixelado" (render em baixa resolução ampliado). Mecânicas:
  drones de reconhecimento, hackear torretas/portas, silenciar poderes,
  câmeras de segurança. O "silenciar" já entrou aqui como o **Selo** do mago.
