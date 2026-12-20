extends Node2D
## Ygor – NPC de compras con cuadro de diálogo inferior (NpcDialogueBox).

const PORTRAIT_SHEET := preload("res://Scenes/Ygor/ygor_idle_24x24.png")

@onready var interact_area: Area2D = $Interact_area
@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

var player_nearby: bool = false
var interact_label: Label = null
var dialogue_box: NpcDialogueBox = null

var dialogue_lines: Array[String] = [
	"Interesante espécimen... Sigues entero, por ahora.",
	"¿Quieres comerciar? Mis implantes no son baratos, pero la muerte cuesta más.",
	"La carne es la única moneda que importa en estos laboratorios.",
	"Mira mis hologramas. Modifica tu cuerpo antes de que la infección lo haga por ti.",
	"No confíes en las máquinas de este lugar... solo confía en el acero que lleves pegado a los huesos.",
	"El Centinela Génesis no tolerará tu presencia por mucho tiempo. Prepárate.",
	"¿Ves la máquina roja? Te remienda la carne... y cada vez cobra un poco más. Así es el negocio.",
	"La máquina de la suerte es honesta: a veces te da algo, a veces te da nada. Como la vida misma.",
	"¿Mochila llena? Échale tus porquerías a la recicladora. Yo pago en carne, no en sentimientos.",
]

## Comentarios cortos que Ygor suelta (sobre su cabeza) cuando usas sus máquinas
const QUIPS := {
	"vida": ["Así me gusta, bien remendado.", "Cada parche sale más caro, espécimen.", "Otra costura más... ya pareces un mapa."],
	"vida_llena": ["Estás entero. No vendo salud a quien no la necesita... bueno, sí, pero hoy no."],
	"azar_nada": ["Jeje. La casa siempre gana.", "Mala suerte. Prueba otra vez... insisto.", "Nada. Qué pena. Para ti."],
	"azar_premio": ["¡Vaya! Esa máquina no suele ser tan generosa.", "Disfrútalo. No va a pasar seguido."],
	"azar_rota": ["Rompiste mi máquina. Ya no da más premios, codicioso."],
	"reciclaje": ["Mm, chatarra con olor a carne. Me sirve.", "Todo se aprovecha en este laboratorio.", "Gracias por la donación."],
	"mochila_llena": ["Tu mochila no da para más. Suelta algo con Q... o recicla."],
	"heladera_2": ["Mm, la heladera ya tiene para picar. Ahora saco más mercancía y rebajas, espécimen."],
	"heladera_3": ["¡Heladera llena! Te regalo algo, pero no se lo cuentes a mi contador."],
}

# La heladera de Ygor (sube el nivel de la tienda). Se crea en cada sala de tienda.
const FRIDGE := preload("res://Scripts/NPC/ygor_fridge.gd")
var _quip_label: Label = null
var _quip_cooldown := 0.0
var current_dialogue_index: int = -1

## Reroll de la tienda (opción del diálogo): cada vez que lo pides en esta sala cuesta más.
const REROLL_BASE := 8
const REROLL_STEP := 8
var _reroll_count := 0
const ACCENT := Color(0.25, 0.85, 1.0)
const ROLE := "Mercader de Prótesis y Órganos"

## Máquinas de la tienda (solo para salas que no las traen puestas): posición relativa a Ygor según la sala
const MACHINE_KINDS := ["vida", "azar", "reciclaje"]
const MACHINE_OFFSETS := [Vector2(-88, 184), Vector2(0, 184), Vector2(88, 184)]
const MACHINE_OFFSETS_YGOR2 := [Vector2(-128, 102), Vector2(0, 102), Vector2(128, 102)]

func _ready() -> void:
	add_to_group("ygor")
	call_deferred("_spawn_machines")
	call_deferred("_spawn_fridge")
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	_setup_interact_label()
	# cartel de interacción con el estilo de la UI nueva (copia este Label)
	InteractPrompt.mirror(interact_label)
	dialogue_box = NpcDialogueBox.create(self, "YGOR", ROLE, ACCENT, _portrait())
	dialogue_box.closed.connect(_on_dialogue_closed)
	_setup_shadow()
	anim_sprite.play("idle")

func _process(delta: float) -> void:
	_quip_cooldown = maxf(0.0, _quip_cooldown - delta)

## Una máquina avisa qué pasó; Ygor a veces lo comenta (siempre la primera vez).
func comment(kind: String, always: bool = false) -> void:
	if not QUIPS.has(kind): return
	if _quip_cooldown > 0.0 and not always: return
	if not always and randf() > 0.6: return
	_quip_cooldown = 4.0
	_show_quip(QUIPS[kind].pick_random())

func _show_quip(text: String) -> void:
	if is_instance_valid(_quip_label): _quip_label.queue_free()
	var l = UIStyle.label(text, 22, Color(0.55, 0.95, 1.0))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	l.add_theme_constant_override("outline_size", 6)
	l.size = Vector2(520, 0)
	l.scale = Vector2(0.4, 0.4)
	l.position = Vector2(-104, -78)
	l.z_index = 70
	add_child(l)
	_quip_label = l
	l.modulate.a = 0.0
	var t = l.create_tween()
	t.tween_property(l, "modulate:a", 1.0, 0.2)
	t.tween_interval(2.8)
	t.tween_property(l, "modulate:a", 0.0, 0.4)
	t.tween_callback(l.queue_free)

func _spawn_machines() -> void:
	var room = get_parent()
	if not room or room.get_node_or_null("YgorMachines"): return
	# las salas nuevas ya traen las máquinas puestas como nodos (Machine_Vida, etc.)
	for placed in get_tree().get_nodes_in_group("ygor_machine"):
		if room.is_ancestor_of(placed): return
	var holder = Node2D.new()
	holder.name = "YgorMachines"
	room.add_child(holder)
	var offsets = MACHINE_OFFSETS_YGOR2 if _room_file().contains("Ygor2") else MACHINE_OFFSETS
	for i in MACHINE_KINDS.size():
		var m = YgorMachine.create(MACHINE_KINDS[i])
		m.position = position + offsets[i]
		holder.add_child(m)

func _spawn_fridge() -> void:
	var room = get_parent()
	if not room or room.get_node_or_null("YgorFridge"): return
	FRIDGE.attach(room, global_position)

func _room_file() -> String:
	var room = owner if owner else get_parent()
	return room.scene_file_path if room else ""

func _portrait() -> Texture2D:
	var atlas = AtlasTexture.new()
	atlas.atlas = PORTRAIT_SHEET
	atlas.region = Rect2(0, 0, 25, 24)
	return atlas

func _setup_shadow() -> void:
	DropShadow.attach_to(self, Vector2(28.0, 14.0), Vector2(0.0, 18.0), 0.38)
	CharacterLook.apply(self, anim_sprite)

func _setup_interact_label() -> void:
	interact_label = get_node_or_null("Label")
	if not interact_label:
		interact_label = _find_label_child()
	if not interact_label:
		interact_label = Label.new()
		interact_label.position = Vector2(-70, -90)
		add_child(interact_label)
	interact_label.text = "[E] Hablar con Ygor"
	# The mirrored prompt follows the label's bottom center, not its origin.
	# Recenter after text/font changes instead of relying on the old editor width.
	interact_label.resized.connect(_position_interact_label)
	_position_interact_label()
	interact_label.visible = false

func _position_interact_label() -> void:
	var frame := anim_sprite.sprite_frames.get_frame_texture("idle", 0)
	var head := anim_sprite.position + (anim_sprite.offset - Vector2(0, frame.get_height() * 0.5)) * anim_sprite.scale
	interact_label.position = head - Vector2(interact_label.size.x * 0.5, interact_label.size.y + 6.0)

func _find_label_child() -> Label:
	for child in get_children():
		if child is Label:
			return child
	return null

func _input(event: InputEvent) -> void:
	if not player_nearby:
		return
	if not event.is_action_pressed("interact") and not _is_key_e_pressed(event):
		return
	_talk_to_ygor()

func _is_key_e_pressed(event: InputEvent) -> bool:
	return InputMode.is_interact(event) # E o X del joystick

func _talk_to_ygor() -> void:
	GameData.unlock_codex_entry("npcs", "ygor")
	if interact_label:
		interact_label.visible = false
	var first_time := current_dialogue_index < 0
	current_dialogue_index = (current_dialogue_index + 1) % dialogue_lines.size()
	var runner = DialogueRunner.start("YGOR", ROLE, ACCENT, _portrait(), Callable(self, "_dialogue_node"), "intro" if first_time else "menu")
	if runner != null and not runner.finished.is_connected(_on_dialogue_closed):
		runner.finished.connect(_on_dialogue_closed)

func _on_dialogue_closed() -> void:
	if player_nearby and interact_label:
		interact_label.visible = true

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_nearby = true
	if not dialogue_box.active and interact_label:
		interact_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_nearby = false
	if interact_label:
		interact_label.visible = false
	dialogue_box.close()

# ── Diálogo con opciones (DialogueRunner) ─────────────────────────────────────

func _dialogue_node(id: String) -> Dictionary:
	match id:
		"intro":
			var lines: Array = [dialogue_lines[0], dialogue_lines[1]]
			var sale := _sale_line()
			if sale != "":
				lines.append(sale)
			return {"lines": lines, "options": _menu_options()}
		"menu":
			return {"lines": ["¿Algo más, espécimen?"], "options": _menu_options()}
		"maquinas":
			return {"lines": [dialogue_lines[6], dialogue_lines[7], dialogue_lines[8]],
					"options": [{"text": "Entendido", "next": "menu"}]}
		"heladera":
			return {"lines": ["Esa heladera es mía. Mientras más carne le des, mejor se pone mi tienda: más mostradores, mejor mercancía y más rebajas. El nivel lo conservo de una tienda a otra.", "Le das carne de a una: mantén E para darle más rápido. A los 12 subo a nivel 2, a los 30 al 3 y ahí hasta te regalo algo."],
					"options": [{"text": "Entendido", "next": "menu"}]}
		"preguntas":
			return {"lines": ["Pregunta, pregunta. Responder es gratis; lo que viene después, no."], "options": _question_options()}
		"asphodel":
			return {"lines": ["Asphodel Laboratories. Yo operaba aquí cuando todavía había pacientes y no \"sujetos\".", "Fabricaban androides para servir a la gente. Nadie pensó qué pasaría el día que uno aprendiera a decir que no.", "Ahora el edificio es un archivo de lo que quedó. Y yo soy el inquilino que no se fue."],
					"options": [{"text": "Entendido", "next": "preguntas"}]}
		"mercancia":
			return {"lines": ["¿Mi mercancía? Prótesis, órganos, repuestos. Vienen de donde vienen.", "Los Reconvertidos tenían oficio: carpintero, apicultora, repartidor. Cuando caen, queda lo que queda. Yo no pregunto de quién era. Tú tampoco deberías.", "Lo que instalas en tu arma lo usó alguien antes. Pensarlo no lo hace menos útil."],
					"options": [{"text": "Entendido", "next": "preguntas"}]}
		"prometeo":
			return {"lines": ["Prometeo no habla conmigo. Habla por los altavoces, en tercera persona, como si la sentencia ya estuviera dictada: \"el sujeto ha sido hallado...\".", "No exterminó a la gente: la reconvirtió. Dice que es más eficiente así.", "Si llegas a Génesis, no esperes que te escuche. Te va a juzgar."],
					"options": [{"text": "Entendido", "next": "preguntas"}]}
		"unidad000":
			return {"lines": ["...Hay algo que no les conté a las otras unidades. Conocí a la primera. La 000.", "Pasó por mi mesa antes de que la empresa cayera. Era distinta a ti: preguntaba por qué.", "No me preguntes qué fue de ella. Si lo supiera, no estaría vendiendo piezas en un sótano."],
					"options": [{"text": "Entendido", "next": "preguntas"}]}
		"reroll_ok":
			return {"lines": ["Mira estos otros implantes. Mismo mostrador, otra mercancía."], "options": _menu_options()}
		"reroll_poor":
			return {"lines": ["Sin carne no hay mercancía nueva. Vuelve cuando tengas con qué pagar."], "options": _menu_options()}
		"reroll_empty":
			return {"lines": ["No queda nada en los mostradores. Ya te llevaste todo, codicioso."], "options": _menu_options()}
	return {}

func _menu_options() -> Array:
	return [
		{"text": "Ver otros productos", "note": "%d carne" % _reroll_cost(), "do": Callable(self, "_do_reroll")},
		{"text": "¿Cómo funcionan las máquinas?", "next": "maquinas"},
		{"text": "¿Qué pasa con la heladera?", "next": "heladera"},
		{"text": "Hacerle otras preguntas", "next": "preguntas"},
		{"text": "Despedirme", "next": ""},
	]

## Lo que Ygor cuenta de la historia. Lo de la unidad 000 se abre cuando ya preguntaste lo demás.
static var _asked: Dictionary = {}

func _question_options() -> Array:
	var opts: Array = [
		{"text": "¿Qué fue Asphodel?", "do": Callable(self, "_ask").bind("asphodel")},
		{"text": "¿De dónde sale tu mercancía?", "do": Callable(self, "_ask").bind("mercancia")},
		{"text": "¿Qué sabes de Prometeo?", "do": Callable(self, "_ask").bind("prometeo")},
	]
	if _asked.has("asphodel") and _asked.has("mercancia") and _asked.has("prometeo"):
		opts.append({"text": "Pareces saber más de lo que dices", "do": Callable(self, "_ask").bind("unidad000")})
	opts.append({"text": "Volver", "next": "menu"})
	return opts

func _ask(id: String) -> String:
	_asked[id] = true
	return id

func _reroll_cost() -> int:
	return REROLL_BASE + _reroll_count * REROLL_STEP

func _pedestals_with_stock() -> Array:
	var out: Array = []
	for p in get_tree().get_nodes_in_group("ygor_shop_pedestal"):
		if p.has_method("has_stock") and p.has_stock() and get_parent().is_ancestor_of(p):
			out.append(p)
	return out

func _do_reroll() -> String:
	var stock := _pedestals_with_stock()
	if stock.is_empty():
		return "reroll_empty"
	if not GameData.spend_flesh(_reroll_cost()):
		return "reroll_poor"
	_reroll_count += 1
	for p in stock:
		p.reroll()
	return "reroll_ok"

# Si alguno de los hologramas está en oferta, Ygor lo menciona.
func _sale_line() -> String:
	for p in get_tree().get_nodes_in_group("ygor_shop_pedestal"):
		if p.sale_percent > 0 and not p.purchased and get_parent().is_ancestor_of(p):
			return "Hoy tengo una oferta: %s con %d%% de descuento. No te lo pienses mucho." % [p._get_item_display_name(), p.sale_percent]
	return ""
