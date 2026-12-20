extends CanvasLayer
class_name DialogueRunner

## Sistema de diálogo con opciones para NPC y escenas narrativas (dic 2026).
## Muestra el mismo cuadro inferior que NpcDialogueBox (nombre con rombo, rol, retrato y texto
## que se escribe solo), pero la conversación es un árbol: cada nodo tiene líneas (se pasan con
## E / clic / A) y, al terminar, una lista de opciones que se eligen con clic, W/S o la
## cruceta, los números 1-9 y E / A. ESC cierra. El juego queda en pausa mientras dura.
##
## Un nodo es un Dictionary:
##   {"lines": ["Hola", "..."],              # opcional; si falta va directo a las opciones
##    "speaker": "VICTORIA", "role": "...",   # opcional: cambia el nombre/rol en este nodo
##    "options": [ {"text": "Comprar", "note": "10 carne", "next": "otro_nodo",
##                  "do": Callable, "enabled": true} ]}
## "next" vacío cierra la conversación. Si "do" devuelve un String, ese es el nodo siguiente.
## El árbol lo entrega un Callable (provider) que recibe el id del nodo: así los textos y
## precios se calculan cada vez que se muestra (por ejemplo el costo del reroll).
## Uso:
##   DialogueRunner.start("YGOR", "Mercader", color, retrato, Callable(self, "_nodo"), "menu")

signal finished

const FONT := preload("res://Art/Fonts/Dekatron-SemiBold.otf")
const GUARD_TIME := 0.18 # ignora entradas justo al abrir (la E que abrió el diálogo)

static var _active: DialogueRunner = null

var speaker: String = ""
var role: String = ""
var accent: Color = Color(0.25, 0.85, 1.0)
var portrait: Texture2D = null
var provider: Callable
var start_id: String = "start"

var _node: Dictionary = {}
var _line_index: int = 0
var _was_paused: bool = false
var _closing: bool = false
var _showing_options: bool = false
var _age: float = 0.0
var _panel: PanelContainer
var _name_label: Label
var _role_label: Label
var _text: Label
var _options_box: VBoxContainer
var _hint: Label
var _typewriter: Tween
var _buttons: Array[Button] = []

static func start(p_speaker: String, p_role: String, p_accent: Color, p_portrait: Texture2D, p_provider: Callable, p_start: String = "start") -> Node:
	if is_instance_valid(_active):
		return _active
	var runner = new()
	runner.speaker = p_speaker
	runner.role = p_role
	runner.accent = p_accent
	runner.portrait = p_portrait
	runner.provider = p_provider
	runner.start_id = p_start
	Engine.get_main_loop().root.add_child(runner)
	_active = runner
	return runner

static func is_open() -> bool:
	return is_instance_valid(_active)

func _init() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_was_paused = get_tree().paused
	get_tree().paused = true
	_build()
	PadFocus.push_modal.call_deferred(self)
	_goto(start_id)

func _process(delta: float) -> void:
	_age += delta

# --- Flujo ---

func _goto(id: String) -> void:
	_node = provider.call(id) if provider.is_valid() else {}
	if _node.is_empty():
		_close()
		return
	_line_index = 0
	_showing_options = false
	_apply_speaker()
	_show_line()

func _apply_speaker() -> void:
	_name_label.text = "◆ " + str(_node.get("speaker", speaker))
	_role_label.text = "|  " + str(_node.get("role", role)) if str(_node.get("role", role)) != "" else ""

func _show_line() -> void:
	var lines: Array = _node.get("lines", [])
	if _line_index >= lines.size():
		_show_options()
		return
	_clear_options()
	_hint.text = "E  Siguiente"
	_set_text(str(lines[_line_index]))

func _set_text(line: String) -> void:
	if _typewriter and _typewriter.is_valid(): _typewriter.kill()
	_text.text = line
	_text.visible_ratio = 0.0
	_typewriter = create_tween()
	_typewriter.tween_property(_text, "visible_ratio", 1.0, clampf(line.length() * 0.018, 0.3, 1.4))

func _typing() -> bool:
	return _typewriter != null and _typewriter.is_valid() and _typewriter.is_running()

func _show_options() -> void:
	var options: Array = _node.get("options", [])
	if options.is_empty():
		_close()
		return
	_showing_options = true
	_clear_options()
	_hint.text = "W / S  Elegir   ·   E  Confirmar   ·   ESC  Salir"
	for i in options.size():
		var opt: Dictionary = options[i]
		var label := "%d.  %s" % [i + 1, str(opt.get("text", ""))]
		if opt.has("note") and str(opt["note"]) != "":
			label += "      " + str(opt["note"])
		var btn = UIStyle.button(label, false, Vector2(0, 40), 18)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.disabled = not bool(opt.get("enabled", true))
		btn.pressed.connect(_pick.bind(i))
		_options_box.add_child(btn)
		_buttons.append(btn)
	_focus_first.call_deferred()

func _focus_first() -> void:
	for b in _buttons:
		if is_instance_valid(b) and not b.disabled:
			b.grab_focus()
			return

func _clear_options() -> void:
	for b in _buttons:
		if is_instance_valid(b):
			_options_box.remove_child(b)
			b.queue_free()
	_buttons.clear()

func _pick(index: int) -> void:
	if _closing: return
	var options: Array = _node.get("options", [])
	if index < 0 or index >= options.size(): return
	var opt: Dictionary = options[index]
	if not bool(opt.get("enabled", true)): return
	var next: String = str(opt.get("next", ""))
	if opt.has("do") and opt["do"] is Callable:
		var result = (opt["do"] as Callable).call()
		if result is String:
			next = result
	if next == "":
		_close()
	else:
		_goto(next)

func _close() -> void:
	if _closing: return
	_closing = true
	if _typewriter and _typewriter.is_valid(): _typewriter.kill()
	var t := create_tween()
	t.tween_property(_panel, "modulate:a", 0.0, 0.15)
	t.tween_interval(0.1) # la E que cerró no debe volver a abrir al NPC
	t.tween_callback(_finish)

func _finish() -> void:
	get_tree().paused = _was_paused
	if _active == self: _active = null
	finished.emit()
	queue_free()

# --- Entrada ---

func _input(event: InputEvent) -> void:
	if _closing or _age < GUARD_TIME: return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return
	if _showing_options:
		_handle_options_input(event)
		return
	var click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if click or InputMode.is_interact(event) or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _typing():
			_typewriter.kill()
			_text.visible_ratio = 1.0
			return
		_line_index += 1
		_show_line()

func _handle_options_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var n: int = event.keycode - KEY_1
		if n >= 0 and n < _buttons.size():
			get_viewport().set_input_as_handled()
			_pick(n)
			return
	if InputMode.is_interact(event):
		var focused := get_viewport().gui_get_focus_owner()
		if focused is Button and not (focused as Button).disabled:
			get_viewport().set_input_as_handled()
			(focused as Button).pressed.emit()

# --- Armado ---

func _build() -> void:
	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 180
	_panel.offset_right = -180
	_panel.offset_bottom = -30
	_panel.offset_top = -31
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN # crece hacia arriba según las opciones
	_panel.add_theme_stylebox_override("panel", _style())
	add_child(_panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	_panel.add_child(row)
	if portrait:
		row.add_child(_portrait())
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(vbox)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	_name_label = _label("", 20, accent)
	header.add_child(_name_label)
	_role_label = _label("", 14, Color(0.6, 0.7, 0.8, 0.7))
	header.add_child(_role_label)
	vbox.add_child(header)
	_text = _label("", 20, Color(0.95, 0.95, 0.95))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(0, 56)
	vbox.add_child(_text)
	_options_box = VBoxContainer.new()
	_options_box.add_theme_constant_override("separation", 6)
	vbox.add_child(_options_box)
	_hint = _label("", 14, Color(accent, 0.75))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vbox.add_child(_hint)
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, 0.15)

func _style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.07, 0.96)
	sb.border_color = Color(accent, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	return sb

func _portrait() -> Control:
	var frame = UIStyle.panel(UIStyle.TEX_SLOT["equipped"])
	frame.custom_minimum_size = Vector2(104, 104)
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var pic = UIStyle.icon(portrait, 88)
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_child(pic)
	return frame

func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l
