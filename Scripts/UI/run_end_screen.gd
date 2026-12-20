extends CanvasLayer
class_name RunEndScreen

## Pantalla de fin de run (muerte o victoria) con el estilo de la UI del juego:
## título grande, pestaña "RESUMEN DE LA RUN", panel con los datos (íconos,
## números que cuentan hacia arriba) y el botón para volver.
## Funciona con mouse, teclado (Enter o E) y joystick (el botón arranca
## enfocado y se aprieta con A).
## Uso:
##   RunEndScreen.show_death(get_tree())
##   RunEndScreen.show_victory(get_tree(), escena, titulo, subtitulo, al_volver)

const ICON_TIME := preload("res://Art/Ui/svg/icon_fire_rate.svg")
const ICON_ROOM := preload("res://Art/Ui/svg/icon_range.svg")
const ICON_KILLS := preload("res://Art/Ui/svg/icon_damage.svg")
const ICON_KILLER := preload("res://Art/Ui/svg/icon_warning.svg")
const ICON_WEAPONS := preload("res://Art/Ui/svg/icon_projectiles.svg")
const ICON_SYNERGY := preload("res://Art/Ui/svg/icon_energy.svg")
const ICON_SCRAP := preload("res://Art/Scrap/Scrap_icon.png")
const FONT_BIG := preload("res://Art/Fonts/Dekatron-SemiBold.otf")
const LAB_SCENE := "res://Scenes/Rooms/lab_room.tscn"
const COLOR_DEATH := Color("#E5484D")
const WINDOW_WIDTH := 600.0
const COUNT_TIME := 0.7
## Muertes con chiste (como los mensajes de muerte de Minecraft). La clave es
## el nombre de la fuente de daño; se elige una frase al azar.
const KILLER_JOKES := {
	"Tu propia gasolina": [
		"Lázaro comprobó que la gasolina sí es inflamable.",
		"Lázaro quiso ver la explosión desde la primera fila.",
		"Lázaro jugó con fuego. Literalmente.",
		"Lázaro olvidó que el disparo y la explosión eran en el mismo lugar.",
	],
}

var victory := false
var demo_completed := false
var title_text := ""
var subtitle_text := ""
var next_scene := LAB_SCENE
var on_return: Callable
var _accent: Color
var _bg: ColorRect
var _header: VBoxContainer
var _window: VBoxContainer
var _rows: VBoxContainer
var _button: Button
var _leaving := false
var death_fx: Control
var death_rows: Array[Dictionary] = []
var death_position := Vector2(-1, -1)
signal OnDeathTitleSlam
signal OnStatRowReveal(index: int)
signal OnKillerStamped
signal OnReturnToLabTriggered

static func show_demo_completed(tree: SceneTree) -> RunEndScreen:
	var s = RunEndScreen.new()
	s.victory = true
	s.demo_completed = true
	s.title_text = "¡GRACIAS POR PROBAR!"
	s.subtitle_text = "FRANKEN GUN"
	tree.paused = true
	tree.root.add_child(s)
	return s

static func show_death(tree: SceneTree, screen_position: Vector2 = Vector2(-1, -1)) -> RunEndScreen:
	RunLog.finish("muerte")
	var s = RunEndScreen.new()
	s.title_text = "HAS MUERTO"
	s.death_position = screen_position
	# Victoria recupera el núcleo y despierta la unidad siguiente (la 000 es Prometeo)
	s.subtitle_text = "UNIDAD %03d CAÍDA  ·  VICTORIA PREPARA LA UNIDAD %03d" % [maxi(GameData.units_lost, 1), maxi(GameData.units_lost, 1) + 1]
	tree.root.add_child(s)
	return s

## title / subtitle vacíos = textos de siempre. "callback" se llama justo antes
## de cambiar de escena (por ejemplo para descongelar al jugador).
static func show_victory(tree: SceneTree, scene: String, title: String = "", subtitle: String = "", callback: Callable = Callable()) -> RunEndScreen:
	RunLog.finish("victoria")
	var s = RunEndScreen.new()
	s.victory = true
	s.next_scene = scene
	s.title_text = title if title != "" else "¡HAS GANADO!"
	s.subtitle_text = subtitle if subtitle != "" else "COMPLETASTE LA RUN. VUELVE AL LABORATORIO A SEGUIR MEJORANDO"
	s.on_return = callback
	tree.root.add_child(s)
	return s

func _ready() -> void:
	layer = 200
	process_mode = Node.PROCESS_MODE_ALWAYS
	_accent = UIStyle.COLOR_TEAL if victory else COLOR_DEATH
	_build()
	if demo_completed:
		_rows.add_child(UIStyle.label("Venciste al primer jefe. ¡Te esperamos en otra run!", 18, UIStyle.COLOR_TEXT))
	else:
		_fill_rows()
	PadFocus.push_modal(self, _button) # con joystick el botón arranca enfocado
	RunLog.screen("Resultado")
	if victory:
		_animate_in()
	else:
		death_fx = preload("res://Scripts/UI/death_monitor.gd").new()
		add_child(death_fx)
		death_fx.setup(self, _bg, _header, _window, _rows, _button, death_rows, death_position)

func _input(event: InputEvent) -> void:
	if _leaving: return
	if demo_completed: return # Los botones manejan Enter/A según el foco.
	if event is InputEventKey and event.echo: return
	var accept = event.is_action_pressed("ui_accept")
	if event is InputEventKey:
		accept = accept or (event.pressed and event.physical_keycode in [KEY_E, KEY_SPACE, KEY_ENTER])
	var click = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	if not victory and death_fx != null and not death_fx.is_ready() and (accept or click):
		get_viewport().set_input_as_handled()
		death_fx.finish_opening()
	elif accept:
		get_viewport().set_input_as_handled()
		_on_return()

# --- Armado ---

func _build() -> void:
	var root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	_bg = ColorRect.new()
	_bg.color = Color(0.03, 0.0, 0.0) if not victory else Color(0.0, 0.03, 0.03)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_bg)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 26)
	center.add_child(column)
	_header = _build_header()
	column.add_child(_header)
	_window = _build_window()
	column.add_child(_window)

func _build_header() -> VBoxContainer:
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var title = Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", FONT_BIG)
	title.add_theme_font_size_override("font_size", 68)
	title.add_theme_color_override("font_color", UIStyle.COLOR_TEXT)
	title.add_theme_color_override("font_outline_color", _accent.darkened(0.45))
	title.add_theme_constant_override("outline_size", 10)
	box.add_child(title)
	var sub = UIStyle.label(subtitle_text, 18, _accent)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	return box

func _build_window() -> VBoxContainer:
	var window = VBoxContainer.new()
	window.add_theme_constant_override("separation", 0)
	window.custom_minimum_size.x = WINDOW_WIDTH
	var tab = UIStyle.title_tab("  DEMO COMPLETADA" if demo_completed else "  RESUMEN DE LA RUN")
	tab.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tab.add_theme_font_size_override("font_size", 18)
	window.add_child(tab)
	var panel = UIStyle.panel(UIStyle.TEX_PANEL_MAIN)
	window.add_child(panel)
	var m = UIStyle.padded(26)
	panel.add_child(m)
	var col = VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	m.add_child(col)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 10)
	col.add_child(_rows)
	col.add_child(UIStyle.divider())
	col.add_child(_build_footer())
	return window

func _build_footer() -> HBoxContainer:
	var footer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	if demo_completed:
		var menu_button = UIStyle.button("VOLVER AL MENÚ", false, Vector2(260, 52), 19)
		menu_button.pressed.connect(_on_demo_menu)
		footer.add_child(menu_button)
		_button = UIStyle.button("SEGUIR", true, Vector2(240, 52), 19)
		_button.pressed.connect(_on_demo_continue)
		footer.add_child(_button)
		_button.grab_focus.call_deferred()
		return footer
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var key = UIStyle.keycap("E", "A")
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER # si no, se estira al alto del botón
	footer.add_child(key)
	_button = UIStyle.button("VOLVER AL LABORATORIO", true, Vector2(300, 52), 19)
	_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_button.pressed.connect(_on_return)
	footer.add_child(_button)
	return footer

# Datos de la run: muerte (con quién te mató) o victoria.
func _fill_rows() -> void:
	var time_text = GameData.format_time(GameData.get_run_elapsed_seconds())
	var time_value = _text_value(time_text)
	if not victory:
		time_value.set_meta("count_to", GameData.get_run_elapsed_seconds())
		time_value.set_meta("is_time", true)
	_add_row(ICON_TIME, "TIEMPO DE LA RUN" if victory else "TIEMPO SOBREVIVIDO", "", time_value)
	if not victory:
		_add_row(ICON_ROOM, "SALAS RECORRIDAS", "", _text_value("1 - %d" % GameData.current_run_room))
	_add_row(ICON_KILLS, "ENEMIGOS ELIMINADOS", "", _count_value(GameData.run_enemies_killed))
	_add_row(ICON_SCRAP, "CHATARRA OBTENIDA", "EN ESTA RUN", _count_value(GameData.run_scrap_collected))
	_add_row(ICON_WEAPONS, "ARMAS", "CON LAS QUE JUGASTE", _weapons_value())
	_add_row(ICON_SYNERGY, "SINERGIAS", "ACTIVADAS", _count_value(GameData.run_synergies.size()))
	_add_synergy_names()
	_add_protocol_summary()
	if not victory:
		var killer = _text_value(GameData.last_killer)
		killer.add_theme_color_override("font_color", COLOR_DEATH)
		killer.add_theme_font_size_override("font_size", 22)
		_add_row(ICON_KILLER, "TE HA MATADO", "FUENTE DE DAÑO", killer)
		_add_joke(GameData.last_killer)

# Nombres de las armas elegidas (distancia + cuerpo a cuerpo), en texto mas chico para que entren.
func _weapons_value() -> Label:
	var names: Array[String] = []
	for id in [GameData.chosen_primary_weapon, GameData.chosen_melee_weapon]:
		names.append(str(CodexKit.entry("weapons", id).get("name", id)))
	var l = _text_value(" + ".join(names))
	l.add_theme_font_size_override("font_size", 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l

# Debajo de la fila de sinergias: cuales fueron, en una linea chica.
func _add_synergy_names() -> void:
	if GameData.run_synergies.is_empty(): return
	var names: Array[String] = []
	for id in GameData.run_synergies:
		names.append(str(SynergyManager.SYNERGIES.get(id, {}).get("name", id)))
	var l = UIStyle.label(", ".join(names), 14, UIStyle.COLOR_MUTED)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rows.add_child(l)

func _add_protocol_summary() -> void:
	var summary: String = GameData.protocol_summary()
	if summary.is_empty(): return
	var definition = OmniaCatalog.protocol_definition(GameData.active_protocol)
	if definition.is_empty(): return
	_rows.add_child(UIStyle.divider())
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var frame = UIStyle.panel(UIStyle.TEX_SLOT["normal"])
	frame.custom_minimum_size = Vector2(44, 44)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var icon = UIStyle.icon(OmniaCatalog.load_icon(definition.icon), 26)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if GameData.active_protocol != "reciclaje_instantaneo":
		icon.modulate = UIStyle.COLOR_TEAL
	frame.add_child(icon)
	row.add_child(frame)
	var texts = VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 3)
	var title = UIStyle.label(definition.name, 17, UIStyle.COLOR_TEAL)
	texts.add_child(title)
	var contribution = UIStyle.label(summary, 14, UIStyle.COLOR_MUTED)
	contribution.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(contribution)
	row.add_child(texts)
	_rows.add_child(row)

# Frase graciosa para algunas muertes (por ejemplo, con tu propia gasolina).
func _add_joke(killer: String) -> void:
	var jokes: Array = KILLER_JOKES.get(killer, [])
	if jokes.is_empty(): return
	var l = UIStyle.label(jokes.pick_random(), 16, UIStyle.COLOR_GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rows.add_child(l)

func _add_row(icon: Texture2D, title: String, subtitle: String, value: Control) -> void:
	if _rows.get_child_count() > 0:
		_rows.add_child(UIStyle.divider())
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.custom_minimum_size.y = 44
	var frame = UIStyle.panel(UIStyle.TEX_SLOT["normal"])
	frame.custom_minimum_size = Vector2(44, 44)
	var ic = UIStyle.icon(icon, 26)
	if icon == ICON_SCRAP: ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if icon != ICON_SCRAP: # el ícono de chatarra ya tiene sus colores
		ic.modulate = _accent
	frame.add_child(ic)
	row.add_child(frame)
	var texts = VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 0)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_child(UIStyle.label(title, 17, UIStyle.COLOR_TEXT))
	if subtitle != "":
		texts.add_child(UIStyle.label(subtitle, 12, UIStyle.COLOR_MUTED))
	row.add_child(texts)
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(value)
	_rows.add_child(row)
	death_rows.append({"row": row, "icon": frame, "value": value})

func _text_value(text: String) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_override("font", FONT_BIG)
	l.add_theme_font_size_override("font_size", 26)
	l.add_theme_color_override("font_color", UIStyle.COLOR_TEXT)
	return l

# Número que cuenta desde 0 cuando aparece la fila.
func _count_value(amount: int) -> Label:
	var l = _text_value("0")
	l.set_meta("count_to", amount)
	return l

func _set_count(value: float, label: Label) -> void:
	label.text = str(int(value))

# --- Animaciones ---

func _animate_in() -> void:
	_bg.modulate.a = 0.0
	create_tween().tween_property(_bg, "modulate:a", 0.88, 0.6)
	_header.modulate.a = 0.0
	_window.modulate.a = 0.0
	for c in _rows.get_children():
		c.modulate.a = 0.0
	await get_tree().process_frame
	if not is_inside_tree(): return
	_slam_header()
	# la ventana está dentro de contenedores: se anima la escala, no la posición
	_window.pivot_offset = Vector2(_window.size.x / 2.0, 0.0)
	_window.scale = Vector2(0.94, 0.94)
	var t = create_tween().set_parallel(true)
	t.tween_property(_window, "modulate:a", 1.0, 0.3).set_delay(0.35)
	t.tween_property(_window, "scale", Vector2.ONE, 0.4).set_delay(0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_cascade_rows(0.6)

# El título cae grande y se asienta con un golpe.
func _slam_header() -> void:
	_header.pivot_offset = _header.size / 2.0
	_header.scale = Vector2(1.6, 1.6)
	var t = create_tween().set_parallel(true)
	t.tween_property(_header, "modulate:a", 1.0, 0.2)
	t.tween_property(_header, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# Las filas entran una por una y los números cuentan hacia arriba.
func _cascade_rows(start: float) -> void:
	var delay = start
	for c in _rows.get_children():
		var t = create_tween()
		t.tween_interval(delay)
		t.tween_property(c, "modulate:a", 1.0, 0.18)
		for label in c.find_children("*", "Label", true, false):
			if label.has_meta("count_to"):
				var count = create_tween()
				count.tween_interval(delay)
				count.tween_method(_set_count.bind(label), 0.0, float(label.get_meta("count_to")), COUNT_TIME).set_ease(Tween.EASE_OUT)
		delay += 0.08

# --- Volver ---

func _on_demo_continue() -> void:
	if _leaving: return
	_leaving = true
	get_tree().paused = false
	queue_free()
	# en el evento: QR de opinión y video de lo que falta ver
	if EventOutro.should_show():
		EventOutro.play(Callable())
	else:
		RunLog.screens_done()

func _on_demo_menu() -> void:
	if _leaving: return
	_leaving = true
	get_tree().paused = false
	queue_free()
	if EventOutro.should_show():
		EventOutro.play(SceneTransition.change_scene.bind("res://Scenes/UI/MainMenu.tscn"))
	else:
		RunLog.screens_done()
		SceneTransition.change_scene("res://Scenes/UI/MainMenu.tscn")

func _on_return() -> void:
	if _leaving: return
	if not victory and death_fx != null:
		if not death_fx.is_ready():
			death_fx.finish_opening()
		else:
			_leaving = true
			OnReturnToLabTriggered.emit()
			death_fx.close_monitor()
		return
	_leaving = true
	var t = create_tween().set_parallel(true)
	t.tween_property(_bg, "modulate:a", 0.0, 0.45)
	t.tween_property(_header, "modulate:a", 0.0, 0.3)
	t.tween_property(_window, "modulate:a", 0.0, 0.3)
	t.chain().tween_callback(_leave)

func _leave() -> void:
	if victory:
		if on_return.is_valid():
			on_return.call()
	else:
		GameData.clear_items()
	var outro = EventOutro.should_show()
	if GameData.is_event_demo():
		GameData.end_event_demo()
	queue_free()
	# en el evento, antes de volver: QR de opinión y video de lo que falta ver
	if outro:
		EventOutro.play(SceneTransition.change_scene.bind(next_scene))
	else:
		RunLog.screens_done()
		SceneTransition.change_scene(next_scene)

# The timeline notifies the screen; public audio hooks are owned/emitted here.
func notify_title_slam() -> void:
	OnDeathTitleSlam.emit()

func notify_stat_row_reveal(index: int) -> void:
	OnStatRowReveal.emit(index)

func notify_killer_stamped() -> void:
	OnKillerStamped.emit()
