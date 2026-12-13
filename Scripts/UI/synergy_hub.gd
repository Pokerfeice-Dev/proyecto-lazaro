extends VBoxContainer
class_name SynergyHub

## Pestaña SINERGIAS del inventario (la de afuera del códice), con dos sub-pestañas:
##   INVESTIGAR   -> el módulo de investigaciones de siempre (siluetas, pistas y receta de
##                   las sinergias que ya compraste y todavía no armaste en una run).
##   DESCUBIERTAS -> las fichas grandes del códice (CodexSynergyCard) de las sinergias que
##                   ya descubriste.
## La categoría SINERGIAS del códice ya no existe: todo vive acá.
## Uso: hub.setup(research_browser); hub.refresh(); hub.focus_first()

const TAB_NORMAL := preload("res://Art/Ui/svg/tab_normal.svg")
const TAB_HOVER := preload("res://Art/Ui/svg/tab_hover.svg")
const TABS := [["investigar", "INVESTIGAR"], ["descubiertas", "DESCUBIERTAS"]]
const COLUMNS := 3

var browser: Control
var _tab := "investigar"
var _buttons: Dictionary = {}
var _count: Label
var _found_page: VBoxContainer
var _found_scroll: ScrollContainer
var _found_grid: GridContainer
var _found_empty: Label
var _found_signature := ""

func setup(research_browser: Control) -> void:
	browser = research_browser
	add_theme_constant_override("separation", 10)
	var bar = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	add_child(bar)
	for t in TABS:
		var btn = Button.new()
		btn.text = t[1]
		btn.custom_minimum_size = Vector2(200, 46)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 20)
		btn.pressed.connect(_set_tab.bind(t[0]))
		PadFocusable.attach(btn)
		bar.add_child(btn)
		_buttons[t[0]] = btn
	_count = UIStyle.label("", 16, UIStyle.COLOR_MUTED)
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(_count)

	# el módulo de investigaciones pasa a vivir adentro de esta pestaña
	if browser.get_parent():
		browser.get_parent().remove_child(browser)
	browser.visible = true
	browser.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	browser.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(browser)

	_build_found_page()
	_set_tab(_tab)

func _build_found_page() -> void:
	_found_page = VBoxContainer.new()
	_found_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_found_page.add_theme_constant_override("separation", 12)
	add_child(_found_page)
	_found_empty = UIStyle.label("", 22, UIStyle.COLOR_MUTED)
	_found_empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_found_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_found_empty.custom_minimum_size = Vector2(0, 120)
	_found_page.add_child(_found_empty)
	_found_scroll = ScrollContainer.new()
	_found_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_found_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UIStyle.style_scroll(_found_scroll)
	_found_page.add_child(_found_scroll)
	var center = CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_found_scroll.add_child(center)
	_found_grid = GridContainer.new()
	_found_grid.columns = COLUMNS
	_found_grid.add_theme_constant_override("h_separation", 16)
	_found_grid.add_theme_constant_override("v_separation", 16)
	center.add_child(_found_grid)

# --- Estado ---

func refresh() -> void:
	var ids: Array = OmniaCatalog.synergy_ids()
	var found: Array = []
	for id in ids:
		if GameData.is_synergy_discovered(id):
			found.append(id)
	var signature := ",".join(found)
	if signature != _found_signature:
		_found_signature = signature
		for c in _found_grid.get_children():
			_found_grid.remove_child(c)
			c.queue_free()
		for id in found:
			_found_grid.add_child(CodexSynergyCard.create(id))
	_found_empty.text = "Todavía no descubriste ninguna sinergia.\nCompra recetas en O.M.N.I.A. y ármalas en una run." if found.is_empty() else ""
	_found_empty.visible = found.is_empty()
	_found_scroll.visible = not found.is_empty()
	browser.configure("synergies", true)
	_count.text = "%d / %d sinergias descubiertas" % [found.size(), ids.size()]
	_apply_tab()

func _set_tab(tab: String) -> void:
	_tab = tab
	_apply_tab()
	if is_inside_tree() and InputMode.is_gamepad():
		focus_first()

func _apply_tab() -> void:
	for key in _buttons:
		_style_tab(_buttons[key], key == _tab)
	browser.visible = _tab == "investigar"
	_found_page.visible = _tab == "descubiertas"

func _style_tab(btn: Button, active: bool) -> void:
	var tex = UIStyle.TEX_TAB_ACTIVE if active else TAB_NORMAL
	var hover = UIStyle.TEX_TAB_ACTIVE if active else TAB_HOVER
	btn.add_theme_stylebox_override("normal", UIStyle.nine_slice(tex))
	btn.add_theme_stylebox_override("hover", UIStyle.nine_slice(hover))
	btn.add_theme_stylebox_override("pressed", UIStyle.nine_slice(UIStyle.TEX_TAB_ACTIVE))
	btn.add_theme_color_override("font_color", UIStyle.COLOR_GOLD if active else UIStyle.COLOR_MUTED)
	btn.add_theme_color_override("font_hover_color", UIStyle.COLOR_TEXT)

## Con joystick, el foco va a la primera ficha de la sub-pestaña abierta.
func focus_first() -> void:
	if _tab == "investigar":
		browser.focus_first()
		return
	for card in _found_grid.get_children():
		if card is Control and card.focus_mode == Control.FOCUS_ALL:
			card.grab_focus()
			return
