extends CanvasLayer
class_name SynergyDetailPopup

## Ficha emergente de una sinergia descubierta: la descripción completa, que en la tarjeta
## del inventario queda cortada. Se abre con clic (o A del joystick) sobre la tarjeta y se
## cierra con ESC (B), Enter o un clic afuera.
## Uso: SynergyDetailPopup.open("snowman")

const ICON_SEARCH := preload("res://Art/Ui/svg/icon_search.svg")
const CANCEL_SOUND := "res://Audio/Sfx/UI_cancelar.wav"
const WINDOW_WIDTH := 640.0

var synergy_id: String = ""
var _window: VBoxContainer
var _closing: bool = false
var _close_btn: Button

static func open(id: String) -> Node:
	var popup = new()
	popup.synergy_id = id
	Engine.get_main_loop().root.add_child(popup)
	return popup

func _init() -> void:
	layer = 250
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_build()
	PadFocus.push_modal.call_deferred(self, _close_btn)

func _input(event: InputEvent) -> void:
	if _closing: return
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode in [KEY_ENTER, KEY_KP_ENTER]):
		get_viewport().set_input_as_handled()
		_play(CANCEL_SOUND)
		close()

func close() -> void:
	if _closing: return
	_closing = true
	var t := create_tween().set_parallel(true)
	t.tween_property(_window, "modulate:a", 0.0, 0.12)
	t.tween_property(_window, "scale", Vector2(0.96, 0.96), 0.12)
	t.chain().tween_callback(queue_free)

func _build() -> void:
	var def: Dictionary = SynergyManager.SYNERGIES.get(synergy_id, {})
	var backdrop := ColorRect.new()
	backdrop.color = Color(0, 0, 0, 0.65)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.gui_input.connect(_on_backdrop_input)
	add_child(backdrop)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_window = VBoxContainer.new()
	_window.add_theme_constant_override("separation", 0)
	_window.custom_minimum_size.x = WINDOW_WIDTH
	center.add_child(_window)
	var tab = UIStyle.title_tab("  SINERGIA DESCUBIERTA")
	tab.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tab.icon = ICON_SEARCH
	tab.add_theme_color_override("icon_normal_color", UIStyle.COLOR_GOLD)
	_window.add_child(tab)
	var panel = UIStyle.panel(UIStyle.TEX_PANEL_MAIN)
	_window.add_child(panel)
	var m = UIStyle.padded(28)
	panel.add_child(m)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	m.add_child(col)
	col.add_child(_header(def))
	col.add_child(UIStyle.divider())
	var desc = UIStyle.label(str(def.get("description", "")), 20, UIStyle.COLOR_TEXT)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(WINDOW_WIDTH - 90.0, 0)
	col.add_child(desc)
	col.add_child(UIStyle.label("COMPONENTES", 14, UIStyle.COLOR_TEAL))
	col.add_child(_recipe())
	col.add_child(UIStyle.divider())
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	col.add_child(footer)
	footer.add_child(UIStyle.keycap("ESC"))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	_close_btn = UIStyle.button("CERRAR", true, Vector2(200, 46), 18)
	_close_btn.pressed.connect(close)
	footer.add_child(_close_btn)
	_animate_in(backdrop)

func _header(def: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	var frame = UIStyle.panel(UIStyle.TEX_SLOT["equipped"])
	frame.custom_minimum_size = Vector2(120, 120)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.add_child(SynergyHalo.create(OmniaCatalog.synergy_tint(synergy_id), true))
	var art = PixelIcon.make(OmniaCatalog.synergy_icon(synergy_id), 92.0, PixelIcon.CARD)
	art.self_modulate = OmniaCatalog.synergy_tint(synergy_id)
	frame.add_child(art)
	row.add_child(frame)
	var info := VBoxContainer.new()
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 6)
	info.add_child(UIStyle.label(str(def.get("name", "")), 32, UIStyle.COLOR_GOLD))
	var weapon_id: String = str(def.get("required_weapon", ""))
	info.add_child(UIStyle.label("ARMA BASE · " + SynergyManager.get_weapon_display_name(weapon_id).to_upper(), 15, UIStyle.COLOR_TEAL))
	row.add_child(info)
	return row

func _recipe() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var parts: Array = OmniaCatalog.synergy_ingredients(synergy_id)
	for i in parts.size():
		var shown: bool = OmniaCatalog.is_ingredient_revealed(synergy_id, i)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 4)
		var chip = UIStyle.panel(UIStyle.TEX_SLOT["normal" if shown else "disabled"])
		chip.custom_minimum_size = Vector2(64, 64)
		if shown:
			chip.add_child(PixelIcon.make(parts[i].icon, 48.0, PixelIcon.SLOT))
		else:
			var q = UIStyle.label("?", 26, Color("#4E6B73"))
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			chip.add_child(q)
		box.add_child(chip)
		var nm = UIStyle.label(str(parts[i].name) if shown else "???", 12, UIStyle.COLOR_MUTED)
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.custom_minimum_size.x = 96
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(nm)
		row.add_child(box)
	return row

func _on_backdrop_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close()

func _animate_in(backdrop: ColorRect) -> void:
	backdrop.modulate.a = 0.0
	_window.modulate.a = 0.0
	backdrop.create_tween().tween_property(backdrop, "modulate:a", 1.0, 0.15)
	await get_tree().process_frame
	_window.pivot_offset = _window.size / 2.0
	_window.scale = Vector2(0.94, 0.94)
	var t := _window.create_tween().set_parallel(true)
	t.tween_property(_window, "modulate:a", 1.0, 0.15)
	t.tween_property(_window, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _play(path: String) -> void:
	if not ResourceLoader.exists(path): return
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	p.bus = "SFX"
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
