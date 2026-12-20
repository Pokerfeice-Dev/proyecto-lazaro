extends HBoxContainer
class_name CodexNpcs

## Pestaña NPCs del códice. Dos divisiones: PERSONAJES (Lázaro) y NPCS (los que
## conoces en el lobby y en las runs). Cada uno es un retrato grande sobre un
## pedestal iluminado, con su idle animado y solo el nombre debajo: la info
## aparece en una ventana al hacer clic (estilo ficha de personaje). Los NPCs
## que todavía no conociste quedan en silueta y no se pueden abrir.

const CATEGORY := "npcs"
const ICON_ROLE := preload("res://Art/Ui/svg/icon_info.svg")
const ICON_PERSON := preload("res://Art/Ui/svg/icon_torso.svg")
const TILE_SIZE := Vector2(380, 500)
const PORTRAIT_ART := 330.0
## Lázaro no es una entrada del códice (siempre lo conoces), así que sus datos
## viven acá. Los stats base salen de PlayerStats para no desactualizarse.
const LAZARO := {
	"name": "Lázaro",
	"role": "PROTAGONISTA",
	"lore": "Sujeto de pruebas de Asphodel Laboratories al que Victoria liberó del complejo. Reconstruido con prótesis y armas recuperadas, se abre paso distrito por distrito para devolverle el bienestar a la humanidad.",
}

func _ready() -> void:
	add_theme_constant_override("separation", 40)
	add_child(_division("PERSONAJES", ICON_PERSON, ["lazaro"]))
	var npcs = []
	for id in CodexData.DATA[CATEGORY].keys():
		npcs.append(id)
	add_child(_division("NPCS", ICON_ROLE, npcs))

func _division(header: String, icon_tex: Texture2D, ids: Array) -> Control:
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	var known = 0
	for id in ids:
		if _is_known(id): known += 1
	box.add_child(CodexKit.section_header(icon_tex, header, "%d / %d" % [known, ids.size()]))
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	for id in ids:
		row.add_child(_tile(id))
	box.add_child(row)
	return box

# --- Datos ---

func _is_known(id: String) -> bool:
	return id == "lazaro" or CodexKit.is_unlocked(CATEGORY, id)

func _name_of(id: String) -> String:
	return LAZARO["name"] if id == "lazaro" else CodexKit.entry(CATEGORY, id).get("name", "???")

func _role_of(id: String) -> String:
	if id == "lazaro": return LAZARO["role"]
	return _role(CodexKit.entry(CATEGORY, id).get("stats", ""))

func _lore_of(id: String) -> String:
	if id == "lazaro": return LAZARO["lore"]
	return CodexKit.entry(CATEGORY, id).get("lore", "")

# Estadísticas base de Lázaro (la ficha de los NPCs no tiene).
func _lazaro_stats() -> String:
	var ps = PlayerStats.new()
	return "Vida: %d | Velocidad: %d | Armas: 6 | Prótesis: torso, piernas y brazos" % [ps.base_max_health, int(ps.base_move_speed)]

# --- Tile (solo sprite + nombre) ---

func _tile(id: String) -> Control:
	var known = _is_known(id)
	var tile = UIStyle.panel(UIStyle.TEX_PANEL_INSET)
	tile.custom_minimum_size = TILE_SIZE
	tile.mouse_filter = Control.MOUSE_FILTER_PASS
	var m = UIStyle.padded(16)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(m)
	var col = VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(col)
	col.add_child(_portrait(id, known, Vector2(TILE_SIZE.x - 32, 390), PORTRAIT_ART))
	var name_label = _title(id, known, 30)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(name_label)
	if known:
		var hint = UIStyle.label("Clic para ver la ficha", 12, UIStyle.COLOR_MUTED)
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(hint)
		CodexDetail.make_clickable(tile, _open_detail.bind(id))
		tile.tooltip_text = "Ver ficha"
	CodexKit.hover_pop(tile)
	CodexKit.watch_new(tile, CATEGORY, id)
	return tile

func _title(id: String, known: bool, font_size: int) -> Label:
	if id == "lazaro":
		var l = UIStyle.label(LAZARO["name"], font_size, UIStyle.COLOR_GOLD)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return l
	return CodexKit.title(CATEGORY, id, known, font_size)

# Retrato: brillo detrás, pedestal abajo y el personaje animado encima.
func _portrait(id: String, known: bool, frame_size: Vector2, art_size: float) -> Control:
	var frame = UIStyle.panel(UIStyle.TEX_SLOT["equipped" if known else "disabled"])
	frame.custom_minimum_size = frame_size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s = CodexKit.stack(frame_size - Vector2(20, 20))
	frame.add_child(s)
	var color = UIStyle.COLOR_GOLD if known else CodexKit.LOCKED_TEXT
	s.add_child(CodexKit.glow_backdrop(color))
	s.add_child(_pedestal(color))
	var m = MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", 16)
	m.add_theme_constant_override("margin_right", 16)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 34)
	var anim = CodexAnim.create(CATEGORY, id, art_size, known, PixelIcon.HERO)
	anim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	anim.size_flags_vertical = Control.SIZE_EXPAND_FILL
	m.add_child(anim)
	s.add_child(m)
	if not known:
		s.add_child(CodexKit.lock_overlay(44))
	return frame

func _pedestal(color: Color) -> Control:
	var holder = Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top = ColorRect.new()
	top.color = Color(color, 0.6)
	_place(top, 0.2, 0.8, 0.86, 3)
	holder.add_child(top)
	var base = ColorRect.new()
	base.color = Color(color, 0.18)
	_place(base, 0.16, 0.84, 0.875, 14)
	holder.add_child(base)
	return holder

func _place(r: ColorRect, left: float, right: float, top: float, height: float) -> void:
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.anchor_left = left
	r.anchor_right = right
	r.anchor_top = top
	r.anchor_bottom = top
	r.offset_bottom = height

# --- Ficha completa (ventana) ---

func _open_detail(id: String) -> void:
	CodexKit.mark_seen(CATEGORY, id)
	var hero = _portrait(id, true, Vector2(400, 480), 350.0)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	box.add_child(CodexKit.tag(ICON_PERSON if id == "lazaro" else ICON_ROLE, _role_of(id), UIStyle.COLOR_TEAL))
	box.add_child(_title(id, true, 46))
	box.add_child(UIStyle.divider())
	box.add_child(CodexKit.lore(_lore_of(id), 19))
	if id == "lazaro":
		box.add_child(CodexKit.section_header(ICON_ROLE, "ESTADÍSTICAS BASE"))
		box.add_child(CodexKit.stat_chips(_lazaro_stats(), 17))
		box.add_child(UIStyle.label("Las mejoras de O.M.N.I.A. y las prótesis de cada run se suman a estos valores.", 14, UIStyle.COLOR_MUTED))
	CodexDetail.open(self, hero, box)

# "Rol: Comerciante / Proveedor" -> "COMERCIANTE / PROVEEDOR"
func _role(stats: String) -> String:
	var colon = stats.find(":")
	return (stats.substr(colon + 1) if colon >= 0 else stats).strip_edges().to_upper()
