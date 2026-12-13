extends CanvasLayer
class_name CodexDetail

## Ventana de detalle del códice (estilo ficha de personaje / "Call of Duty"):
## aparece sobre el inventario con el arte grande a la izquierda, la info a la
## derecha y, abajo, un bloque opcional (por ejemplo las sinergias del arma).
## Se cierra con Esc / B, con el botón o haciendo clic fuera de la ventana.
##
## Uso:
##   CodexDetail.open(self, hero_control, info_control, extra_control)

const LAYER_DETAIL := 240
const WINDOW_WIDTH := 1500.0

var _window: PanelContainer
var _closing: bool = false

static func open(host: Node, hero: Control, info: Control, extra: Control = null) -> CodexDetail:
	var d = CodexDetail.new()
	d.layer = LAYER_DETAIL
	d.process_mode = Node.PROCESS_MODE_ALWAYS
	host.get_tree().root.add_child(d)
	d._build(hero, info, extra)
	return d

func _build(hero: Control, info: Control, extra: Control) -> void:
	var dim = ColorRect.new()
	dim.color = UIStyle.COLOR_BACKDROP
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_window = UIStyle.panel(UIStyle.TEX_PANEL_MAIN)
	_window.custom_minimum_size = Vector2(WINDOW_WIDTH, 0)
	center.add_child(_window)
	var m = UIStyle.padded(28)
	_window.add_child(m)
	var col = VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	m.add_child(col)

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 30)
	hero.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(hero)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	col.add_child(row)

	if extra != null:
		col.add_child(extra)

	var close_btn = UIStyle.button("CERRAR", false, Vector2(220, 46), 18)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close)
	PadFocusable.attach(close_btn)
	col.add_child(close_btn)
	close_btn.grab_focus.call_deferred()

	# Entrada suave: la ventana sube un poco mientras se aclara.
	_window.modulate.a = 0.0
	_window.scale = Vector2(0.96, 0.96)
	_window.resized.connect(func(): _window.pivot_offset = _window.size / 2.0)
	var tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_window, "modulate:a", 1.0, 0.16)
	tw.tween_property(_window, "scale", Vector2.ONE, 0.16)

func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close()

func _input(event: InputEvent) -> void:
	if _closing: return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

func close() -> void:
	if _closing: return
	_closing = true
	queue_free()

## Fila "SE COMBINA EN / SINERGIAS": una tarjeta por sinergia, en bloque que
## se acomoda solo. "title" es el encabezado de la sección.
static func synergy_section(title: String, syn_ids: Array, empty_text: String) -> Control:
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.add_child(CodexKit.section_header(preload("res://Art/Ui/svg/icon_damage.svg"), title, "%d" % syn_ids.size()))
	if syn_ids.is_empty():
		var l = UIStyle.label(empty_text, 14, UIStyle.COLOR_MUTED)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(600, 0)
		box.add_child(l)
		return box
	var flow = HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 14)
	for id in syn_ids:
		flow.add_child(CodexSynergyCard.create(id))
	box.add_child(flow)
	return box

## Hace que una ficha (PanelContainer, etc.) abra algo al hacer clic o al
## apretar aceptar con el joystick. No hace nada si la ficha está bloqueada.
static func make_clickable(c: Control, on_open: Callable) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	c.gui_input.connect(func(event: InputEvent):
		var click = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
		if click or event.is_action_pressed("ui_accept"):
			c.accept_event()
			on_open.call())
