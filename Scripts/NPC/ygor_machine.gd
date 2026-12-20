extends Node2D
class_name YgorMachine

## Máquinas de uso múltiple de la tienda de Ygor (como las de The Binding of Isaac).
##   "vida"      -> cura un 20% de la vida máxima (cada uso cura un poco menos, mínimo 10%) y cuesta más
##   "azar"      -> paga carne y sale un objeto, un poco de vida, carne de vuelta o nada; cada tirada cuesta más
##   "reciclaje" -> se come el último objeto de la mochila y devuelve carne según la pieza (la mitad que antes)
## El aumento de precio se guarda en GameData.ygor_machine_uses y dura toda la partida: al entrar a
## otra tienda de Ygor la máquina sigue con el precio que ya había subido (no se reinicia por sala).
## Son una escena (Scenes/Ygor/ygor_machine.tscn) con su sprite animado, cuerpo, zona de
## interacción, cartel y luz; las tres variantes (vida, suerte, recicladora) son escenas
## heredadas que solo cambian `kind`, así se pueden poner a mano en cualquier sala.
## Si una sala de Ygor no las trae, ygor.gd las crea con YgorMachine.create().

# se carga con load() y no con preload() porque la escena usa este mismo script (referencia circular)
const SCENE_PATH := "res://Scenes/Ygor/ygor_machine.tscn"
const STORE_PATHS := preload("res://Scripts/NPC/hologram_ygor_store.gd")

# Nerf (dic 2026): curaba demasiado y barato. Ahora sube más rápido de precio y cada uso cura menos.
const VIDA_BASE_COST := 12
const VIDA_COST_STEP := 6
const VIDA_HEAL_RATIO := 0.2
const VIDA_HEAL_DECAY := 0.02
const VIDA_HEAL_MIN := 0.1
const AZAR_COST := 8
const AZAR_COST_STEP := 3
const AZAR_MAX_ITEMS := 2
const AZAR_HEAL_RATIO := 0.1
const AZAR_FLESH_BACK := 12
# Carne que devuelve la recicladora según el tier de la pieza (1 básica, 2 media, 3 fuerte; ver
# EnemyDrops.TIER). Es la mitad de lo que daba antes (10 cuerpo / 14 arma, sin importar la pieza).
const RECYCLE_BODY := {1: 3, 2: 5, 3: 8}
const RECYCLE_WEAPON := {1: 4, 2: 7, 3: 10}
# Piezas que valen menos que su tier (archivo -> carne): la mandíbula de las abejas carnívoras es mala.
const RECYCLE_WEAK := {"mandibula_carnivora.tres": 2}

const COLORS := {
	"vida": Color(1.0, 0.32, 0.38),
	"azar": Color(1.0, 0.8, 0.25),
	"reciclaje": Color(0.45, 1.0, 0.55),
}
# animación del sprite de cada máquina (la de la suerte rota usa "azar_off")
const ANIM_OFF := "azar_off"
const SPIN_SPEED := 3.0
const TITLES := {
	"vida": "Máquina de vida",
	"azar": "Máquina de la suerte",
	"reciclaje": "Recicladora",
}

@export_enum("vida", "azar", "reciclaje") var kind: String = "vida"

# usos y premios de esta máquina en lo que va de la partida (se guardan en GameData)
var uses: int:
	get: return int(GameData.ygor_machine_uses.get(kind, 0))
	set(value): GameData.ygor_machine_uses[kind] = value
var items_given: int:
	get: return int(GameData.ygor_machine_uses.get(kind + "_premios", 0))
	set(value): GameData.ygor_machine_uses[kind + "_premios"] = value
var broken := false
var player_in_range := false
var player_ref: Node2D = null
var _busy := false
var _time := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var interact_area: Area2D = $InteractArea
@onready var label: Label = $Label
@onready var glow: PointLight2D = $Glow
@onready var _sfx: AudioStreamPlayer2D = $Sfx

# crea una máquina suelta (para salas que no la traen puesta)
static func create(machine_kind: String) -> YgorMachine:
	var m = (load(SCENE_PATH) as PackedScene).instantiate() as YgorMachine
	m.kind = machine_kind
	m.name = "YgorMachine_" + machine_kind
	return m

func _ready() -> void:
	add_to_group("ygor_machine")
	interact_area.body_entered.connect(_on_body_entered)
	interact_area.body_exited.connect(_on_body_exited)
	# cartel de interacción con el estilo de la UI nueva (copia este Label)
	InteractPrompt.mirror(label)
	DropShadow.attach_to(self, Vector2(34.0, 12.0), Vector2(0.0, 1.0), 0.4)
	broken = kind == "azar" and items_given >= AZAR_MAX_ITEMS # ya dio todos sus premios en una tienda anterior
	_apply_look()
	_update_label()

# --- Aspecto ---

# sprite y luz según el tipo de máquina (y si está agotada)
func _apply_look() -> void:
	sprite.play(ANIM_OFF if broken else kind)
	glow.color = COLORS[kind]
	glow.enabled = not broken

func _process(delta: float) -> void:
	if broken: return
	_time += delta
	glow.energy = 0.45 + sin(_time * 3.0) * 0.1

# --- Cartel ---

func _cost() -> int:
	match kind:
		"vida": return VIDA_BASE_COST + uses * VIDA_COST_STEP
		"azar": return AZAR_COST + uses * AZAR_COST_STEP
	return 0

# Cuánto cura el próximo uso: baja 2 puntos por cada uso de la partida (piso 10%).
func _vida_ratio() -> float:
	return maxf(VIDA_HEAL_MIN, VIDA_HEAL_RATIO - uses * VIDA_HEAL_DECAY)

# _use_vida ya sumó el uso al cobrar: el que se acaba de pagar curaba con el valor de antes.
func _vida_ratio_before_use() -> float:
	return maxf(VIDA_HEAL_MIN, VIDA_HEAL_RATIO - (uses - 1) * VIDA_HEAL_DECAY)

func _update_label() -> void:
	if not label: return
	label.text = _label_text()

func _label_text() -> String:
	var title: String = TITLES[kind]
	if broken:
		return "%s\nAgotada" % title
	match kind:
		"vida":
			if player_in_range:
				return "%s\n+%d%% de vida\n[E] Comprar (%d carne)" % [title, int(round(_vida_ratio() * 100.0)), _cost()]
			return "%s\n%d carne" % [title, _cost()]
		"azar":
			if player_in_range:
				return "%s\nObjeto, vida o nada\n[E] Comprar (%d carne)" % [title, _cost()]
			return "%s\n%d carne" % [title, _cost()]
		_:
			var item = _recycle_target()
			if not item:
				return "%s\nMochila vacía" % title
			if player_in_range:
				return "%s\n%s\n[E] Reciclar\n+%d carne" % [title, item.item_name, _recycle_value(item)]
			return title

# --- Uso ---

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"): return
	player_in_range = true
	player_ref = body
	_update_label()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"): return
	player_in_range = false
	player_ref = null
	_update_label()

func _input(event: InputEvent) -> void:
	if broken or _busy or not player_in_range: return
	if not InputMode.is_interact(event): return
	_use()

func _use() -> void:
	match kind:
		"vida": _use_vida()
		"azar": _use_azar()
		"reciclaje": _use_reciclaje()
	_update_label()

func _pay(amount: int) -> bool:
	if not GameData.spend_flesh(amount):
		_flash_error()
		_float_text("Te faltan %d carne" % maxi(1, amount - GameData.flesh), Color(1.0, 0.5, 0.5))
		return false
	return true

func _use_vida() -> void:
	var stats = _stats()
	if not stats or stats.current_health >= stats.max_health:
		_float_text("¡Vida llena!", Color(1, 1, 1))
		_flash_error()
		_ygor_comment("vida_llena")
		return
	if not _pay(_cost()): return
	uses += 1
	_heal(_vida_ratio_before_use())
	_feedback()
	_ygor_comment("vida", uses == 1)

func _use_azar() -> void:
	if not _pay(_cost()): return
	uses += 1
	_busy = true
	await _spin()
	_busy = false
	var roll = randf()
	if roll < 0.22:
		_give_random_item()
	elif roll < 0.45:
		if not _heal(AZAR_HEAL_RATIO):
			_float_text("Nada...", Color(0.7, 0.7, 0.7))
	elif roll < 0.6:
		GameData.add_flesh(AZAR_FLESH_BACK)
		_float_text("+%d carne" % AZAR_FLESH_BACK, COLORS["azar"])
	else:
		_float_text("Nada...", Color(0.7, 0.7, 0.7))
		_ygor_comment("azar_nada", uses == 1)
	_update_label()

func _use_reciclaje() -> void:
	var item = _recycle_target()
	if not item:
		_flash_error()
		_float_text("Mochila vacía", Color(0.8, 0.8, 0.8))
		return
	var inv = _inventory()
	if not inv: return
	var value = _recycle_value(item)
	inv.remove_item(item)
	GameData.add_flesh(value)
	_float_text("+%d carne" % value, COLORS["reciclaje"])
	_feedback()
	_ygor_comment("reciclaje", true)

# --- Ayudas ---

# Ygor comenta lo que pasa en sus máquinas (siempre la primera vez, después a veces)
func _ygor_comment(key: String, always: bool = false) -> void:
	var ygor = get_tree().get_first_node_in_group("ygor")
	if ygor and ygor.has_method("comment"):
		ygor.comment(key, always)

func _stats():
	if not player_ref: return null
	return player_ref.get("stats")

func _inventory() -> Node:
	if not player_ref: return null
	return player_ref.get_node_or_null("Inventory")

func _heal(ratio: float) -> bool:
	var stats = _stats()
	if not stats: return false
	var missing = stats.max_health - stats.current_health
	var amount = mini(missing, maxi(1, int(round(stats.max_health * ratio))))
	if amount <= 0: return false
	stats.heal(amount)
	if player_ref.has_method("_show_heal_text"):
		player_ref._show_heal_text(amount)
	return true

func _give_random_item() -> void:
	var inv = _inventory()
	var paths: Array = STORE_PATHS.BODY_ITEM_PATHS + STORE_PATHS.WEAPON_ITEM_PATHS
	var item = load(paths.pick_random()) as ItemData
	if not inv or not item:
		return
	inv.add_or_drop(item) # mochila llena: cae al piso
	RunLog.note_item(item)
	items_given += 1
	_float_text(item.item_name, COLORS["azar"])
	_feedback()
	if items_given >= AZAR_MAX_ITEMS:
		broken = true
		_apply_look()
		_ygor_comment("azar_rota", true)
	else:
		_ygor_comment("azar_premio")

func _recycle_target() -> ItemData:
	var inv = _inventory() if player_ref else _any_player_inventory()
	if not inv or inv.items.is_empty(): return null
	return inv.items.back()

func _any_player_inventory() -> Node:
	var p = get_tree().get_first_node_in_group("player")
	return p.get_node_or_null("Inventory") if p else null

func _recycle_value(item: ItemData) -> int:
	if not item: return 0
	var path := item.resource_path
	var weak: Dictionary = RECYCLE_WEAK
	if weak.has(path.get_file()):
		return int(weak[path.get_file()])
	var tier: int = int(EnemyDrops.TIER.get(path, 2))
	if "/Weapons/" in path:
		return int(RECYCLE_WEAPON[tier])
	return int(RECYCLE_BODY[tier])

func _spin() -> void:
	sprite.speed_scale = SPIN_SPEED # los rodillos giran rápido mientras tira
	var t = create_tween()
	for i in 4:
		t.tween_property(self, "scale", Vector2(1.06, 0.95), 0.06)
		t.tween_property(self, "scale", Vector2.ONE, 0.06)
	await t.finished
	sprite.speed_scale = 1.0

func _feedback() -> void:
	if _sfx: _sfx.play()
	var t = create_tween()
	t.tween_property(self, "modulate", Color(1.6, 1.6, 1.6), 0.08)
	t.tween_property(self, "modulate", Color.WHITE, 0.25)

func _flash_error() -> void:
	var t = create_tween()
	t.tween_property(self, "modulate", Color(1.4, 0.4, 0.4), 0.08)
	t.tween_property(self, "modulate", Color.WHITE, 0.3)

func _float_text(text: String, color: Color) -> void:
	var l = UIStyle.label(text, 22, color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.scale = Vector2(0.45, 0.45)
	l.z_index = 70
	l.size = Vector2(200, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-45, -70)
	add_child(l)
	var t = l.create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 26, 0.9)
	t.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.4)
	t.chain().tween_callback(l.queue_free)
