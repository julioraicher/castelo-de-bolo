class_name ClassStats
extends Resource
## Atributos de uma classe (o "chapéu" que a unidade está usando).
## Cada classe é um arquivo .tres em res://config/classes/. Abra no Godot e
## mude os números pelo Inspector: não precisa programar.

@export var id: StringName = &"recruta"
@export var display_name := "Recruta"
## Ficha do menu (seção Classes): quem a classe é no mundo do jogo.
## Epíteto = apelido curto; descrição = identidade em 2-4 frases (não é história).
@export var epiteto := ""
@export_multiline var descricao := ""

@export_group("Visual")
## Modelo 3D animado (KayKit). O mesmo modelo traz várias armas e chapéus;
## só as partes listadas em visible_meshes aparecem.
@export var model: PackedScene
@export var visible_meshes: PackedStringArray = []
## Nome da malha da capa, que é pintada com a cor do time.
@export var cape_mesh := ""
## Cor do chapéu exibido no pedestal do castelo.
@export var hat_color := Color.WHITE
## Formato do chapéu do pedestal (HatPad.make_hat).
@export_enum("elmo", "capuz", "chapeu_pontudo", "kasa", "kabuto", "faixa", "mascara_oni", "eboshi", "orelhas", "cesto", "barril", "hachimaki", "coque", "prato", "tokin", "bico", "mascara_lisa", "halo", "tengai", "kabuto_rachado", "shishi", "kanzashi", "kodama", "raijin", "capacete") var hat_style := "elmo"
## Visual ninja (NinjaVisual): nome da função que monta as peças (ex.: "_samurai").
## Vazio = modelo KayKit original, só com a capa na cor do time.
@export var estilo_ninja := ""
## Escala da cabeça (1 = KayKit original; menor = proporção mais realista).
@export var escala_cabeca := 1.0
## Escala de mãos e pés (golpe e passo leem de longe; Ciclo 2.2).
@export var escala_extremidades := 1.0
## Escala do boneco inteiro (Ronin maior, Kitsune mais miúda).
@export var escala_modelo := 1.0
## Jeito do dash (só o visual; distância, tempo e recarga são os mesmos para
## todos): "" cambalhota padrão, "rolar" cambalhota pesada (pó e tremor no
## pouso), "rolamento", "ninja" corrida inclinada com os braços para trás,
## "chama" o corpo some num lampejo de fogo-raposa e reaparece no fim,
## "fantasma", "brota", "relampago", "polvora", "tropeco" (Unit._start_dodge e
## _fim_dash; cada estilo novo entra nos dois).
@export var dash_estilo := ""
## Personalidade do corpo (Ciclo 2.34, scripts/actors/personalidade.gd): jeito
## de ficar parado, correr, pousar do dash e finalizar herói. Um de "pesado",
## "samurai", "ninja", "atirador", "trapalhao", "curioso", "sereno", "predador".
## Vazio = neutro (recruta). Só visual, fora o golpe de finalização (que é
## igual para todos na regra: tempo, alcance e recompensa vêm do GameConfig).
@export var personalidade := ""
## Multiplicador da animação exagerada desta classe (GameConfig.exagero_animacao).
## Pesados (Ronin) amassam menos; leves (Kitsune) mais.
@export var exagero := 1.0

@export_group("Atributos")
@export var max_hp := 60.0
@export var move_speed := 6.5
## melee = golpe em cone; ranged = dispara projétil; healer = dispara magia e cura aliados.
@export_enum("melee", "ranged", "healer") var attack_kind := "melee"
@export var damage := 8.0
@export var attack_range := 2.4
## Abertura do golpe corpo a corpo, em graus.
@export var attack_arc_deg := 110.0
@export var attack_cooldown := 0.8
## Velocidade do empurrão no alvo (m/s). Distância empurrada = v²/80 (8 -> 0,8 m).
@export var knockback := 6.0
@export var projectile_speed := 30.0
## Golpe corpo a corpo: só acerta (com dano) quem está a mais de alcance_min m.
## Lâmina na ponta de uma haste (naginata do Sohei): quem está colado leva só o
## empurrão do cabo. 0 = acerta do corpo até o alcance.
@export var alcance_min := 0.0
## Golpe corpo a corpo pelas costas ou pelo lado do alvo: dano × (1 + dano_costas).
## O Samurai pune quem vira as costas (Ciclo 2.10). 0 = sem bônus.
@export var dano_costas := 0.0
## Dano do projétil cai com a distância percorrida: 100% até queda_dist_ini m e
## queda_dano_min no alcance (attack_range). queda_dist_ini 0 = sem queda.
@export var queda_dist_ini := 0.0
@export var queda_dano_min := 1.0
## Visual e comportamento do projétil: bomba cai em parábola e explode em área.
@export_enum("flecha", "magia", "shuriken", "bomba", "talisma", "fogo", "chi", "vento", "nota", "grou", "fio", "semente", "trovao", "garrafa") var projetil := "flecha"
## Bomba: raio da explosão (m).
@export var explosao_raio := 2.2
@export_group("Combo")
## Animações do combo corpo a corpo, em ordem (golpes seguidos em até
## COMBO_WINDOW s). Vazio = sempre anim_attack.
@export var combo_anims: PackedStringArray = []
## O último golpe do combo multiplica dano e empurrão por este valor.
@export var combo_finisher_mult := 1.4
## Classes de tiro: tiros seguidos até o golpe final (0 = sem combo). O final
## do shuriken vira um leque; o de fogo explode (combo_finisher_mult no dano).
@export var combo_tiros := 0
## O último golpe do combo corpo a corpo gira 360° em volta (Kusarigama) em vez
## de descer na vertical.
@export var final_giro := false

@export_group("Defesa (botão direito) e habilidade rápida (Q)")
## Botão direito = DEFESA para todas as classes (bloqueio + contra-golpe).
## Q = habilidade rápida com recarga curta:
## cura = cura aliados em volta; tiro_carregado = tiro cheio na hora (atravessa /
## bomba maior); armadilha = solta estrepes/mina; investida = corte em avanço
## (skill_radius m); pisao = onda de choque curta em volta; corrida = acelera
## você e quem estiver perto. "bloqueio" (antigo) = sem Q.
## varrida = giro da naginata que acerta só a faixa entre alcance_min e skill_radius
## e dá escudo aos aliados perto (Sohei); gancho = corrente que PUXA o primeiro
## inimigo na linha até skill_radius m (Kusarigama).
@export_enum("nenhum", "cura", "bloqueio", "tiro_carregado", "armadilha", "investida", "pisao", "corrida", "varrida", "gancho", "agarrao", "rasteira", "rajada", "mergulho", "roubar_rosto", "dobrar", "laco", "sono", "flecha_arrancada", "mordida", "teia", "raizes", "para_raios", "poca") var skill := "nenhum"
## Nome mostrado no HUD ao lado da tecla Q.
@export var skill_name := ""
## Uma linha do que o Q faz, na ficha do menu Classes (caça 2026-11-19: antes era
## um dicionário no código e herói novo ficava em branco). Teste exige.
@export var skill_desc := ""
## Recarga do Q em s (cura usa heal_cooldown e armadilha usa trap_cooldown).
@export var skill_cooldown := 5.0
## Investida/pisão: dano. Corrida: multiplicador de velocidade.
@export var skill_value := 10.0
## Investida: distância (m). Pisão/corrida: raio (m).
@export var skill_radius := 4.0
## Corrida: duração (s).
@export var skill_duration := 2.5
@export_range(0.0, 1.0) var block_reduction := 0.7
## Segundos para carga máxima do tiro.
@export var charge_time := 1.0
## Dano na carga máxima (multiplicador). A velocidade da flecha sobe até 1,5x.
@export var charge_damage_mult := 2.0
## Estrepes: dano em quem pisa, lentidão (multiplicador de velocidade) e tempo.
@export var trap_damage := 15.0
@export var trap_slow := 0.5
@export var trap_slow_time := 2.0
@export var trap_cooldown := 4.0
## Quantas armadilhas do mesmo dono podem existir ao mesmo tempo.
@export var trap_max := 3
## estrepes = fura e deixa lento; mina = explode e empurra.
@export_enum("estrepes", "mina") var trap_kind := "estrepes"

## Multiplica o tempo da maquininha fabricar este chapéu (nível 1 e 2).
## Classe um pouco mais forte = chapéu um pouco mais raro (Ciclo 2.12d).
@export var chapeu_tempo_mult := 1.0

@export_group("Construção")
## Velocidade de obra nas oficinas (0 = não constrói; Construtor 1 a 2).
@export var velocidade_obra := 0.0
## Classe de oficina: id da classe do pátio de onde ela vem (Ronin Oni ->
## guerreiro). Com a oficina pronta, a maquininha dessa classe sobe para o
## nível 2. Vazio = nenhuma.
@export var classe_base: StringName = &""

@export_group("Caminhos (Ciclo 2.21)")
## Classe do pátio: as duas evoluções OPOSTAS da casa dela, na ordem dos
## tapetes (esquerda, direita). Pisar num tapete com madeira escolhe o caminho e
## sela o outro pela partida. Vazio = a barraquinha não evolui.
@export var caminhos: Array[ClassStats] = []
## Classe evoluída: nome curto do caminho (tapete, estandarte, avisos). Ex.: "Luz".
@export var caminho_nome := ""

@export_group("Heróis raros (Ciclo 2.23)")
## Classe do pátio: os heróis raros do nível 6 do bairro (2 ou mais). O
## Construtor escolhe um no painel; os outros ficam fora da partida. Vazio = o
## bairro para no nível 5. Herói novo = um .tres aqui, sem código de regra se
## ele só usa poderes que já existem.
@export var herois: Array[ClassStats] = []
## Herói: uma linha de estilo no painel da escolha ("tanque que agarra").
@export var estilo_linha := ""
## Casco (Kappa): dano que chega por trás (mais de 110° do rosto) × (1 − casco).
@export_range(0.0, 0.95) var casco := 0.0
## Não é empurrado (Tennin flutua no manto).
@export var knock_imune := false
## O corpo flutua um pouco acima do chão, balançando (só visual).
@export var flutua := false
## Heróis 2.27. Não cai de primeira (Ochimusha): o golpe que mataria deixa 1 de
## vida e vira fantasma por HeroisConfig.fantasma_tempo s; abate nesse tempo volta.
@export var nao_cai := false
## Golpe final do combo deixa um risco no chão que corta de novo (fração do dano)
## HeroisConfig.eco_atraso s depois, no mesmo lugar (Ochimusha). 0 = sem eco.
@export_range(0.0, 2.0) var eco_corte := 0.0
## Q com cargas (flechas nas costas do Ochimusha): cada uma volta em
## skill_cooldown s. 0 = Q comum de recarga única.
@export var cargas_q := 0
## O dash solta a peça da assinatura do personagem (Assinatura.DADOS["peca"]).
@export var dash_peca := false
## Kaminari-kozō (Heróis 2.27): correr e o dash enchem a carga estática; cheia,
## o próximo acerto descarrega em cadeia (HeroisNatureza).
@export var carga_estatica := false

@export_group("Poder de Chi (E)")
## Poder do E (Chi), liberado quando o medidor de Chi enche.
## muralha = Muralha de Fé do Sohei (aliados em volta ganham escudo e pressa,
## inimigos na borda são empurrados para fora); ciranda = a Kusarigama gira a
## corrente em volta (pulsos que acertam só a ponta e arremessam).
@export_enum("nenhum", "redemoinho", "chuva_de_flechas", "bencao", "furia", "leque", "selo", "coluna_fogo", "mutirao", "campo_minado", "bombardeio", "muralha", "ciranda", "pisao_grande", "jato", "redemoinho_longe", "revoada", "susto", "grou", "danca", "hipnose", "onibi", "arrastao", "puxar_fios", "bosque", "relampago", "andaime") var power := "nenhum"
@export var power_name := ""
## Uma linha do que o E faz, na ficha do menu Classes. Teste exige.
@export var power_desc := ""
## Raio de efeito (m).
@export var power_radius := 3.0
## redemoinho/chuva_de_flechas: dano por pulso; bencao: fração da vida curada;
## corrida: multiplicador de velocidade.
@export var power_value := 10.0
## Duração (s) do efeito.
@export var power_duration := 2.0
## bencao: escudo que absorve dano, por aliado.
@export var power_shield := 0.0
@export_group("Super (R)")
## maior = o poder E em versão gigante (raio, dano e duração maiores);
## sombra = invisível por pouco tempo, mais rápido, golpe de surpresa.
@export_enum("maior", "sombra", "proprio") var super_tipo := "maior"
## super_tipo "proprio" (heróis raros): qual R sai. Hoje: dohyo, mergulho3,
## carga_caidos, festa_vila, mil_grous, casulo, requiem, veu, tambores, floresta,
## saideira (despacho em Herois.super_proprio; a IA em BotHerois.super_r).
@export var super_poder := ""
## Nome no HUD. Vazio = "Super " + power_name.
@export var super_nome := ""
## Uma linha do que o R faz, na ficha. Obrigatória no "proprio"; vazia nos outros
## = texto montado ("versão gigante" do E, ou a sombra com os números do cfg).
@export var super_desc := ""

@export_group("Sons (assinatura da classe)")
## Nomes em Sfx.SOUNDS. Vazio = som genérico antigo. O som segue o elemento
## da classe (docs: sons/direcao-sonora.md), não o evento.
@export var som_poder := ""
@export var som_super := ""
@export var som_golpe_final := ""
## Arma do golpe de perto (2026-12-04, "porrada no ouvido"): a camada do acerto que
## diz o que bateu. corte = lâmina (katana, naginata, foice); pancada = pau, martelo,
## punho, cabeça. Vazio = corte. Tiro e magia usam o som do projétil.
@export_enum("corte", "pancada") var som_arma := "corte"

@export_group("Cura (clérigo)")
@export var heal_amount := 0.0
@export var heal_radius := 0.0
@export var heal_cooldown := 4.0
@export_group("Princesa")
## Multiplicador de velocidade ao carregar a princesa (antes do peso do bolo).
@export var carry_speed_mult := 0.75

@export_group("Herói raro")
## Herói do Nv6 (tools/gerar_herois.gd marca). Vale os multiplicadores
## GameConfig.heroi_vida_mult, heroi_dano_mult e heroi_recarga_mult.
@export var heroi := false

@export_group("Animações")
@export var anim_idle := "Idle"
@export var anim_run := "Running_A"
@export var anim_attack := "1H_Melee_Attack_Chop"


## Recarga do Q em segundos, com os multiplicadores da regra (sem o do modo teste).
## Fonte única: Unit.quick_cooldown e a ficha do menu Classes leem daqui
## (revisão 2026-11-19: a ficha mostrava a da cura e a da armadilha erradas).
func recarga_q(cfg: Resource) -> float:
	var base := skill_cooldown
	match skill:
		"cura":
			base = heal_cooldown
		"armadilha":
			base = trap_cooldown
	var m: float = cfg.rapida_cooldown_mult
	if heroi:
		m *= cfg.heroi_recarga_mult
	return base * m
