extends Node2D

## La heladera de Ygor (dic 2026, idea de Marcos). Le das carne de a una por pulsación (mantén E
## para darle más rápido) y la tienda sube de nivel. El nivel se guarda en
## GameData.ygor_machine_uses["heladera"], así que dura toda la partida y se conserva en las
## próximas tiendas, igual que el precio de las máquinas.
##   Nivel 1: la tienda de siempre (4 pedestales).
##   Nivel 2 (12 carne en total): +2 pedestales con objetos medios o mejores y siempre una oferta.
##   Nivel 3 (30 carne en total): +2 pedestales más, uno es un regalo gratis, y dos ofertas del 40-50 %.
## Los pedestales nuevos aparecen en el momento; los que ya estaban puestos mejoran en la
## siguiente tienda. Ygor la crea en cada sala de tienda (ygor.gd); no hace falta ponerla a mano.

const PEDESTAL_SCENE := "res://Scenes/Ygor/hologram_ygor_store.tscn"
const LEVEL_TOTALS := [0, 12, 30] # carne acumulada para llegar al nivel 1, 2 y 3
const EXTRA_PEDESTALS := {1: 0, 2: 2, 3: 4} # pedestales extra que hay en cada nivel
const SALE_TARGET := {1: 0, 2: 1, 3: 2} # ofertas aseguradas
const SALE_PERCENTS := {1: [20, 30, 40], 2: [30, 40], 3: [40, 50]}
const MIN_TIER := {1: 1, 2: 2, 3: 2} # mínimo de calidad de los objetos (EnemyDrops.TIER)
const EXTRA_TYPES := ["WeaponItem", "BodyItem", "RandomItem", "WeaponItem"]
const HOLD_DELAY := 0.4
const HOLD_STEP := 0.12
const ACCENT := Color(0.55, 0.95, 1.0)
const STEEL := Color("aeb9c4")
const STEEL_DARK := Color("6b7886")
const FLESH := Color("d8435a")

var player_in_range := false
var _hold := 0.0
var _hold_step := 0.0
var _flash := 0.0
var _time := 0.0
var _shown_level := 1
var _extras: Array = []
var _label: Label = null
var _area: Area2D = null

# Crea la heladera en la sala de tienda, cerca de Ygor.
static func attach(room: Node, ygor_pos: Vector2) -> Node2D:
	var f := (load("res://Scripts/NPC/ygor_fridge.gd") as GDScript).new() as Node2D
	f.name = "YgorFridge"
	room.add_child(f)
	f.global_position = ygor_pos + Vector2(140.0, 40.0)
	f.call_deferred("setup", ygor_pos)
	return f

func _ready() -> void:
	add_to_group("ygor_fridge")
	z_index = 3
	DropShadow.attach_to(self, Vector2(36.0, 12.0), Vector2(0.0, 1.0), 0.4)
	var body := StaticBody2D.new()
	var bshape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28.0, 16.0)
	bshape.shape = rect
	bshape.position = Vector2(0.0, -8.0)
	body.add_child(bshape)
	add_child(body)
	_area = Area2D.new()
	_area.collision_layer = 0
	var ashape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 46.0
	ashape.shape = circle
	ashape.position = Vector2(0.0, -16.0)
	_area.add_child(ashape)
	add_child(_area)
	_area.body_entered.connect(_on_body_entered)
	_area.body_exited.connect(_on_body_exited)

# --- Estado ---

func total() -> int:
	return int(GameData.ygor_machine_uses.get("heladera", 0))

func level() -> int:
	var lv := 1
	for i in LEVEL_TOTALS.size():
		if total() >= int(LEVEL_TOTALS[i]):
			lv = i + 1
	return lv

# Se ejecuta ya con la sala armada: coloca la heladera bien, y aplica el nivel que ya tenía la partida.
func setup(ygor_pos: Vector2) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var room := get_parent()
	var spots := _find_free_spots(room, ygor_pos, 130.0, 1, 60.0, 0.9)
	if not spots.is_empty():
		global_position = spots[0]
	_make_label(room)
	_shown_level = level()
	_apply_level(_shown_level, false)
	_update_label()

func _make_label(room: Node) -> void:
	var source: Label = null
	for p in _room_pedestals():
		source = p.get_node_or_null("Label")
		if source: break
	if source:
		_label = source.duplicate() as Label
	else:
		_label = UIStyle.label("", 22, ACCENT)
	add_child(_label)
	_label.offset_top -= 34.0
	_label.offset_bottom -= 34.0
	InteractPrompt.mirror(_label)

func _update_label() -> void:
	if not _label: return
	var lv := level()
	var title := "Heladera de Ygor"
	if lv >= LEVEL_TOTALS.size():
		_label.text = "%s\nTienda nivel %d (máximo)" % [title, lv]
	elif player_in_range:
		_label.text = "%s · Nivel %d\n%d/%d carne\n[E] Darle de comer (1 carne)" % [title, lv, total(), int(LEVEL_TOTALS[lv])]
	else:
		_label.text = "%s\nTienda nivel %d" % [title, lv]

# --- Interacción ---

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"): return
	player_in_range = true
	_update_label()

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"): return
	player_in_range = false
	_hold = 0.0
	_update_label()

func _input(event: InputEvent) -> void:
	if not player_in_range or not InputMode.is_interact(event): return
	_hold = 0.0
	_hold_step = 0.0
	_donate()

func _process(delta: float) -> void:
	_time += delta
	_flash = maxf(0.0, _flash - delta * 4.0)
	queue_redraw()
	if not player_in_range or not Input.is_action_pressed("interact"):
		_hold = 0.0
		return
	_hold += delta
	if _hold < HOLD_DELAY: return
	_hold_step -= delta
	if _hold_step <= 0.0:
		_hold_step = HOLD_STEP
		_donate()

func _donate() -> void:
	if level() >= LEVEL_TOTALS.size():
		return
	if not GameData.spend_flesh(1):
		_float_text("Te falta carne", Color(1.0, 0.5, 0.5))
		_hold = 0.0
		return
	GameData.ygor_machine_uses["heladera"] = total() + 1
	_flash = 1.0
	var lv := level()
	if lv != _shown_level:
		_shown_level = lv
		_level_up(lv)
	_update_label()

func _level_up(lv: int) -> void:
	_float_text("¡Tienda nivel %d!" % lv, ACCENT)
	var sfx = get_tree().get_first_node_in_group("teleport_sfx")
	if sfx: sfx.play()
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.12, 0.92), 0.08)
	t.tween_property(self, "scale", Vector2.ONE, 0.2)
	_apply_level(lv, true)
	var ygor = get_tree().get_first_node_in_group("ygor")
	if ygor and ygor.has_method("comment"):
		ygor.comment("heladera_%d" % lv, true)

# --- Efectos del nivel ---

func _room_pedestals() -> Array:
	var out: Array = []
	var room := get_parent()
	for p in get_tree().get_nodes_in_group("ygor_shop_pedestal"):
		if room and room.is_ancestor_of(p):
			out.append(p)
	return out

func _apply_level(lv: int, animate: bool) -> void:
	var target := int(EXTRA_PEDESTALS[lv])
	if _extras.size() < target:
		_spawn_extras(lv, target, animate)
	if not animate:
		_upgrade_existing(lv)
		_ensure_sales(lv)

# Los pedestales de siempre mejoran al entrar a la tienda: si su objeto no llega al mínimo, se cambia.
func _upgrade_existing(lv: int) -> void:
	var want := int(MIN_TIER[lv])
	for p in _room_pedestals():
		if _extras.has(p) or not p.has_stock(): continue
		p.min_tier = want
		if p.chosen_item_data and int(EnemyDrops.TIER.get(p.chosen_item_data.resource_path, 2)) < want:
			p.reroll()

func _ensure_sales(lv: int) -> void:
	var target := int(SALE_TARGET[lv])
	if target <= 0: return
	var percents: Array = SALE_PERCENTS[lv]
	var peds: Array = _room_pedestals().filter(func(p): return p.has_stock())
	var on_sale: Array = peds.filter(func(p): return p.sale_percent > 0)
	for p in on_sale:
		if p.sale_percent < int(percents.min()):
			p.set_sale(int(percents.pick_random()))
	var rest: Array = peds.filter(func(p): return p.sale_percent == 0)
	rest.shuffle()
	for i in mini(target - on_sale.size(), rest.size()):
		rest[i].set_sale(int(percents.pick_random()))

func _spawn_extras(lv: int, target: int, animate: bool) -> void:
	var room := get_parent()
	var need := target - _extras.size()
	var center := _pedestal_center()
	var spots := _find_free_spots(room, center, 100.0, need, 72.0)
	var scene := load(PEDESTAL_SCENE) as PackedScene
	for i in spots.size():
		var index := _extras.size()
		var ped = scene.instantiate()
		var is_gift := lv >= 3 and index == int(EXTRA_PEDESTALS[3]) - 1
		ped.shop_item_type = EXTRA_TYPES[index % EXTRA_TYPES.size()]
		ped.min_tier = int(MIN_TIER[lv])
		ped.name = "Hologram_Ygor_Extra%d" % (index + 1)
		room.add_child(ped)
		ped.global_position = spots[i]
		_extras.append(ped)
		if is_gift:
			_make_gift.call_deferred(ped)
		if animate:
			ped.scale = Vector2(0.1, 0.1)
			ped.create_tween().tween_property(ped, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _make_gift(ped) -> void:
	if not is_instance_valid(ped): return
	var owned: Array = []
	var player = get_tree().get_first_node_in_group("player")
	var inv = player.get_node_or_null("Inventory") if player else null
	if inv:
		for it in inv.items:
			owned.append(it.resource_path)
	var pool: Array = ped.BODY_ITEM_PATHS + ped.WEAPON_ITEM_PATHS
	pool = pool.filter(func(p): return not owned.has(p) and int(EnemyDrops.TIER.get(p, 2)) >= 2)
	if pool.is_empty(): return
	var strong: Array = pool.filter(func(p): return int(EnemyDrops.TIER.get(p, 2)) >= 3)
	var path: String = strong.pick_random() if (not strong.is_empty() and randf() < 0.5) else pool.pick_random()
	ped.make_gift(load(path) as ItemData)

func _pedestal_center() -> Vector2:
	var peds := _room_pedestals()
	if peds.is_empty():
		return global_position
	var sum := Vector2.ZERO
	for p in peds:
		sum += p.global_position
	return sum / float(peds.size())

# --- Búsqueda de lugares libres en el piso de la sala ---

# Celdas del piso sin pared, objeto ni colisión, lejos de la puerta, del spawn y de todo lo que
# ya está en la tienda. Elige las que quedan más cerca de la distancia pedida alrededor del centro.
func _find_free_spots(room: Node, center: Vector2, want_dist: float, count: int, min_sep: float, y_bias: float = 0.0) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var floor_layer := room.get_node_or_null("Floor") as TileMapLayer
	if floor_layer == null or count <= 0:
		return result
	var walls := room.get_node_or_null("Walls") as TileMapLayer
	var objects := room.get_node_or_null("Tile_Objects") as TileMapLayer
	# cada cosa de la tienda deja un radio libre (las máquinas más, por el cartel que llevan encima)
	var taken: Array = []
	var radii := {"ygor": 56.0, "ygor_machine": 84.0, "ygor_shop_pedestal": min_sep, "ygor_fridge": 64.0}
	for group in radii:
		for n in get_tree().get_nodes_in_group(group):
			if n != self and n is Node2D and room.is_ancestor_of(n):
				taken.append([(n as Node2D).global_position, float(radii[group])])
	for extra in ["Door", "player_spawn"]:
		var n := room.get_node_or_null(extra) as Node2D
		if n: taken.append([n.global_position, 110.0 if extra == "Door" else 70.0])
	var space := get_world_2d().direct_space_state
	var query := PhysicsShapeQueryParameters2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	query.shape = circle
	query.collision_mask = 31
	query.collide_with_areas = false
	var scored: Array = []
	for cell in floor_layer.get_used_cells():
		var world := floor_layer.to_global(floor_layer.map_to_local(cell))
		if _layer_has_tile(walls, world) or _layer_has_tile(objects, world): continue
		var too_close := false
		for t in taken:
			if world.distance_to(t[0]) < float(t[1]):
				too_close = true
				break
		if too_close: continue
		query.transform = Transform2D(0.0, world + Vector2(0.0, -8.0))
		var blocked := false
		for hit in space.intersect_shape(query, 6):
			var col = hit.get("collider")
			if col and not col.is_in_group("player") and not col.is_in_group("enemy"):
				blocked = true
				break
		if blocked: continue
		scored.append([absf(world.distance_to(center) - want_dist) + absf(world.y - center.y) * y_bias + randf() * 14.0, world])
	scored.sort_custom(func(a, b): return a[0] < b[0])
	for entry in scored:
		if result.size() >= count: break
		var pos: Vector2 = entry[1]
		var ok := true
		for r in result:
			if pos.distance_to(r) < min_sep:
				ok = false
				break
		if ok:
			result.append(pos)
	return result

func _layer_has_tile(layer: TileMapLayer, world: Vector2) -> bool:
	if layer == null: return false
	return layer.get_cell_source_id(layer.local_to_map(layer.to_local(world))) != -1

# --- Dibujo ---

func _draw() -> void:
	var lv := level()
	# cuerpo
	draw_rect(Rect2(-14, -48, 28, 48), STEEL)
	draw_rect(Rect2(-14, -48, 28, 48), STEEL_DARK, false, 1.5)
	draw_line(Vector2(-14, -30), Vector2(14, -30), STEEL_DARK, 1.5) # separación del congelador
	draw_line(Vector2(9, -44), Vector2(9, -34), STEEL_DARK, 2.0) # manijas
	draw_line(Vector2(9, -27), Vector2(9, -10), STEEL_DARK, 2.0)
	# ventanita con carne que brilla
	var glow := 0.55 + 0.25 * sin(_time * 3.0) + _flash * 0.4
	draw_rect(Rect2(-9, -25, 14, 12), Color(FLESH.r * glow, FLESH.g * glow, FLESH.b * glow))
	draw_rect(Rect2(-9, -25, 14, 12), STEEL_DARK, false, 1.0)
	# luces de nivel
	for i in 3:
		var on := i < lv
		draw_circle(Vector2(-6 + i * 6, -39), 2.0, ACCENT if on else Color(0.2, 0.25, 0.3))
	# barra de progreso al siguiente nivel
	if lv < LEVEL_TOTALS.size():
		var from := float(LEVEL_TOTALS[lv - 1])
		var to := float(LEVEL_TOTALS[lv])
		var ratio := clampf((float(total()) - from) / (to - from), 0.0, 1.0)
		draw_rect(Rect2(-11, -6, 22, 3), Color(0.15, 0.17, 0.2))
		draw_rect(Rect2(-11, -6, 22 * ratio, 3), FLESH)
	if _flash > 0.0:
		draw_rect(Rect2(-14, -48, 28, 48), Color(1, 1, 1, _flash * 0.35))

func _float_text(text: String, color: Color) -> void:
	var l = UIStyle.label(text, 22, color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	l.scale = Vector2(0.45, 0.45)
	l.z_index = 70
	l.size = Vector2(200, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-45, -88)
	add_child(l)
	var t = l.create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 26, 0.9)
	t.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.4)
	t.chain().tween_callback(l.queue_free)
