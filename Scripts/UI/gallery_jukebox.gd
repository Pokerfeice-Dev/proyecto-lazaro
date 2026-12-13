extends Control
class_name GalleryJukebox

## Pestaña GALERÍA de O.M.N.I.A.: una rocola. Los discos (portadas por zona) se pasan a
## izquierda y derecha; el del centro es el elegido y al reproducirlo el vinilo sale por
## detrás de la tapa y gira. Qué discos hay y cuáles están desbloqueados lo dice
## GalleryData; la reproducción la maneja SceneTransition (play_gallery_track).
##   - Pestaña MÚSICA: las pistas del OST.
##   - Pestaña BOCETOS: bocetos y arte conceptual (GalleryData.SKETCHES).
## Controles: izquierda / derecha elegir disco, Enter o clic en el disco del centro
## reproducir o detener, arriba / abajo cambiar de pestaña, rueda del mouse para pasar discos.

signal progress_changed

const ICON_LOCK := preload("res://Art/Ui/svg/icon_lock.svg")
const ICON_MUSIC := preload("res://Art/Ui/svg/icon_music.svg")
const FONT_TITLE := preload("res://Art/Fonts/Dekatron-SemiBold.otf")
const TAB_NORMAL := preload("res://Art/Ui/svg/tab_normal.svg")
const TAB_HOVER := preload("res://Art/Ui/svg/tab_hover.svg")

# Cómo se ve un disco según su distancia al centro (0 = el elegido), en un escenario con
# disco central de 340 px; todo se escala con el alto disponible.
const BASE_SIZE := 340.0
const DIST_X := [0.0, 340.0, 540.0, 670.0, 770.0]
const SIZES := [340.0, 220.0, 150.0, 104.0, 76.0]
const ALPHAS := [1.0, 0.72, 0.42, 0.2, 0.0]
const GOLD := Color("#F4C45E")

var _tab := "musica"
var _items: Array = []
var _index := 0
var _pos := 0.0
var _scale := 1.0
var _center := Vector2.ZERO
var _vinyl_slide := 0.0
var _bg_path := "?"
var _blur_cache: Dictionary = {}
var _sleeves: Array = []

var _bg_old: TextureRect
var _bg_new: TextureRect
var _stage: Control
var _vinyl: Vinyl
var _tab_buttons: Dictionary = {}
var _zone_buttons: Dictionary = {}
var _zone_row: HBoxContainer
var _progress_label: Label
var _info: VBoxContainer
var _title: Label
var _subtitle: Label
var _desc: Label
var _time_left: Label
var _time_right: Label
var _bar_bg: ColorRect
var _bar_fill: ColorRect
var _prev_btn: Button
var _next_btn: Button
var _main_btn: Button
var _hint: Label

# --- Piezas internas ---

## Tapa del disco: la portada, un marco con el color de la zona y, si falta
## desbloquearlo, una silueta oscura con candado.
class Sleeve extends Control:
	signal clicked
	var cover: TextureRect
	var frame: Panel
	var style: StyleBoxFlat
	var accent := Color.WHITE

	func setup(tex: Texture2D, locked: bool, color: Color, lock_tex: Texture2D, fit: bool) -> void:
		accent = color
		mouse_filter = Control.MOUSE_FILTER_STOP
		var back = ColorRect.new()
		back.color = Color("#0A1218")
		back.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(back)
		cover = TextureRect.new()
		cover.texture = tex
		cover.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if fit else TextureRect.STRETCH_SCALE
		cover.set_anchors_preset(Control.PRESET_FULL_RECT)
		cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if locked:
			cover.modulate = Color(0.07, 0.08, 0.1)
		add_child(cover)
		if locked:
			var lock = TextureRect.new()
			lock.texture = lock_tex
			lock.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			lock.anchor_left = 0.3
			lock.anchor_right = 0.7
			lock.anchor_top = 0.3
			lock.anchor_bottom = 0.7
			lock.modulate = Color(1, 1, 1, 0.55)
			lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(lock)
		frame = Panel.new()
		style = StyleBoxFlat.new()
		style.bg_color = Color(0, 0, 0, 0)
		frame.add_theme_stylebox_override("panel", style)
		frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(frame)
		set_selected(false)

	func set_selected(on: bool) -> void:
		style.set_border_width_all(5 if on else 2)
		style.border_color = accent if on else accent.darkened(0.55)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit()
			accept_event()

## Vinilo: surcos, brillos que se ven al girar y una etiqueta con el color de la zona.
class Vinyl extends Control:
	var accent := Color.WHITE

	func _draw() -> void:
		var c = size * 0.5
		var r = minf(size.x, size.y) * 0.5
		draw_circle(c, r, Color("#0B0E11"))
		for k in range(1, 9):
			draw_arc(c, r * (0.40 + k * 0.065), 0.0, TAU, 96, Color(1, 1, 1, 0.045 if k % 2 == 0 else 0.09), 1.5)
		draw_arc(c, r * 0.78, 0.35, 1.05, 24, Color(1, 1, 1, 0.2), 7.0)
		draw_arc(c, r * 0.78, 0.35 + PI, 1.05 + PI, 24, Color(1, 1, 1, 0.2), 7.0)
		draw_circle(c, r * 0.31, accent.darkened(0.2))
		draw_circle(c, r * 0.31 - 7.0, accent)
		draw_circle(c + Vector2(r * 0.19, 0.0), 6.0, Color(0.05, 0.07, 0.09, 0.9))
		draw_circle(c, r * 0.05, Color("#0B0E11"))

# --- Construcción ---

func _ready() -> void:
	clip_contents = true
	_build()
	resized.connect(_layout_static)
	if SceneTransition.has_signal("gallery_track_finished"):
		SceneTransition.gallery_track_finished.connect(_on_track_finished)
	refresh()

func _build() -> void:
	_bg_old = _make_bg()
	_bg_new = _make_bg()
	var shade = TextureRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.62), Color(0, 0, 0, 0.9)])
	var gt = GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 256
	shade.texture = gt
	add_child(shade)

	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_vinyl = Vinyl.new()
	_vinyl.z_index = 5
	_vinyl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_vinyl)

	_build_top_bar()
	_build_info()

func _make_bg() -> TextureRect:
	var bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(1, 1, 1, 0.0)
	add_child(bg)
	return bg

func _build_top_bar() -> void:
	var top = HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 22.0
	top.offset_right = -22.0
	top.offset_top = 14.0
	top.offset_bottom = 58.0
	top.add_theme_constant_override("separation", 8)
	add_child(top)
	for entry in [["musica", "MÚSICA"], ["bocetos", "BOCETOS"]]:
		var b = Button.new()
		b.text = entry[1]
		b.custom_minimum_size = Vector2(150, 44)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 19)
		b.pressed.connect(_set_tab.bind(entry[0]))
		top.add_child(b)
		_tab_buttons[entry[0]] = b

	_zone_row = HBoxContainer.new()
	_zone_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_zone_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_zone_row.add_theme_constant_override("separation", 6)
	top.add_child(_zone_row)
	for z in GalleryData.ZONES:
		var zb = Button.new()
		zb.text = z.short
		zb.flat = true
		zb.focus_mode = Control.FOCUS_NONE
		zb.add_theme_font_size_override("font_size", 17)
		zb.pressed.connect(_jump_to_zone.bind(z.id))
		_zone_row.add_child(zb)
		_zone_buttons[z.id] = zb

	_progress_label = UIStyle.label("", 16, UIStyle.COLOR_MUTED)
	_progress_label.custom_minimum_size = Vector2(190, 0)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top.add_child(_progress_label)

func _build_info() -> void:
	_info = VBoxContainer.new()
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info.add_theme_constant_override("separation", 6)
	add_child(_info)

	_title = Label.new()
	_title.add_theme_font_override("font", FONT_TITLE)
	_title.add_theme_font_size_override("font_size", 40)
	_title.add_theme_color_override("font_color", UIStyle.COLOR_TEXT)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_title.add_theme_constant_override("outline_size", 10)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.add_child(_title)

	_subtitle = UIStyle.label("", 18, UIStyle.COLOR_TEAL)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.add_child(_subtitle)

	_desc = UIStyle.label("", 16, UIStyle.COLOR_MUTED)
	_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc.custom_minimum_size = Vector2(0, 46)
	_info.add_child(_desc)

	var bar_row = HBoxContainer.new()
	bar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bar_row.add_theme_constant_override("separation", 12)
	_info.add_child(bar_row)
	_time_left = UIStyle.label("0:00", 15, UIStyle.COLOR_MUTED)
	bar_row.add_child(_time_left)
	_bar_bg = ColorRect.new()
	_bar_bg.color = Color(1, 1, 1, 0.14)
	_bar_bg.custom_minimum_size = Vector2(460, 6)
	_bar_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar_row.add_child(_bar_bg)
	_bar_fill = ColorRect.new()
	_bar_fill.color = GOLD
	_bar_fill.size = Vector2(0, 6)
	_bar_bg.add_child(_bar_fill)
	_time_right = UIStyle.label("0:00", 15, UIStyle.COLOR_MUTED)
	bar_row.add_child(_time_right)

	var btn_row = HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 14)
	_info.add_child(btn_row)
	_prev_btn = UIStyle.button("<", false, Vector2(64, 50), 22)
	_prev_btn.focus_mode = Control.FOCUS_NONE
	_prev_btn.pressed.connect(_move.bind(-1))
	btn_row.add_child(_prev_btn)
	_main_btn = UIStyle.button("REPRODUCIR", true, Vector2(280, 50), 21)
	_main_btn.focus_mode = Control.FOCUS_NONE
	_main_btn.pressed.connect(_toggle_play)
	btn_row.add_child(_main_btn)
	_next_btn = UIStyle.button(">", false, Vector2(64, 50), 22)
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.pressed.connect(_move.bind(1))
	btn_row.add_child(_next_btn)

	_hint = UIStyle.label("Flechas: elegir disco   ·   Enter o clic en el disco: reproducir   ·   Arriba y abajo: cambiar de pestaña", 14, UIStyle.COLOR_MUTED)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.add_child(_hint)

# --- Datos ---

## Vuelve a leer qué está desbloqueado (se llama cada vez que se abre la pestaña).
func refresh() -> void:
	var keep_id := ""
	if _index >= 0 and _index < _items.size():
		keep_id = _items[_index].id
	_items = _build_items()
	_index = 0
	if keep_id != "":
		for i in _items.size():
			if _items[i].id == keep_id:
				_index = i
	elif _tab == "musica":
		_index = _start_index()
	_pos = float(_index)
	_rebuild_sleeves()
	for key in _tab_buttons:
		_style_tab(_tab_buttons[key], key == _tab)
	_zone_row.visible = _tab == "musica"
	if _tab == "musica":
		var p = GalleryData.progress()
		_progress_label.text = "%d / %d desbloqueados" % [p.x, p.y]
	else:
		var total := 0
		var open := 0
		for it in _items:
			if it.get("placeholder", false): continue
			total += 1
			if not it.locked: open += 1
		_progress_label.text = "%d / %d bocetos" % [open, total]
	progress_changed.emit()
	_layout_static()
	_update_info()
	_apply_layout()

func _build_items() -> Array:
	if _tab == "musica":
		return GalleryData.music_items()
	var items = GalleryData.sketch_items()
	if items.is_empty():
		for i in 4:
			items.append({
				"id": "pendiente_%d" % i, "kind": "sketch", "number": i + 1, "zone": "", "color": GOLD,
				"cover": "", "locked": true, "placeholder": true,
				"title": "Boceto bloqueado", "subtitle": "Bocetos y arte conceptual",
				"desc": "Aquí irán apareciendo los bocetos y el arte conceptual de enemigos y jefes a medida que avances.",
			})
	return items

# Al abrir la galería queda elegido el tema que está sonando; si no, el primero desbloqueado.
func _start_index() -> int:
	var playing = SceneTransition.get_gallery_track_id()
	for i in _items.size():
		if playing != "" and _items[i].id == playing:
			return i
	for i in _items.size():
		if _items[i].get("fresh", false):
			return i
	for i in _items.size():
		if not _items[i].locked:
			return i
	return 0

func _rebuild_sleeves() -> void:
	for s in _sleeves:
		s.queue_free()
	_sleeves.clear()
	for i in _items.size():
		var item = _items[i]
		var tex: Texture2D = null
		if item.cover != "" and ResourceLoader.exists(item.cover):
			tex = load(item.cover)
		var sleeve = Sleeve.new()
		_stage.add_child(sleeve)
		sleeve.setup(tex, item.locked, item.color, ICON_LOCK, item.kind == "sketch")
		sleeve.clicked.connect(_on_sleeve_clicked.bind(i))
		_sleeves.append(sleeve)

# --- Pestañas y selección ---

func _set_tab(tab: String) -> void:
	if tab == _tab: return
	_tab = tab
	_bg_path = "?"
	_items = []
	_index = 0
	refresh()

func _jump_to_zone(zone_id: String) -> void:
	for i in _items.size():
		if _items[i].zone == zone_id:
			_select(i)
			return

func _move(step: int) -> void:
	if _items.is_empty(): return
	_select(clampi(_index + step, 0, _items.size() - 1))

func _select(i: int) -> void:
	if i == _index: return
	# la pista nueva que estabas mirando deja de ser nueva al pasar a otra
	var leaving = _current()
	if not leaving.is_empty() and leaving.get("fresh", false):
		GalleryData.mark_track_seen(leaving.id)
		leaving.fresh = false
	_index = i
	_update_info()

func _on_sleeve_clicked(i: int) -> void:
	if i == _index:
		_toggle_play()
	else:
		_select(i)

func _current() -> Dictionary:
	if _index >= 0 and _index < _items.size():
		return _items[_index]
	return {}

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree(): return
	if event.is_action_pressed("ui_left"):
		_move(-1)
	elif event.is_action_pressed("ui_right"):
		_move(1)
	elif event.is_action_pressed("ui_accept"):
		_toggle_play()
	elif event.is_action_pressed("ui_up"):
		_set_tab("musica")
	elif event.is_action_pressed("ui_down"):
		_set_tab("bocetos")
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		_move(-1)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		_move(1)
	else:
		return
	get_viewport().set_input_as_handled()

# --- Reproducción ---

func _toggle_play() -> void:
	var item = _current()
	if item.is_empty() or item.kind != "track" or item.locked: return
	if SceneTransition.get_gallery_track_id() == item.id:
		SceneTransition.stop_gallery_track()
	else:
		SceneTransition.play_gallery_track(item.id)
	_update_info()

# Al terminar un tema pasa al siguiente desbloqueado, como una rocola.
func _on_track_finished() -> void:
	if not is_inside_tree() or _tab != "musica": return
	for i in range(_index + 1, _items.size()):
		if not _items[i].locked:
			_select(i)
			SceneTransition.play_gallery_track(_items[i].id)
			_update_info()
			return
	_update_info()

func _is_playing(item: Dictionary) -> bool:
	return not item.is_empty() and item.kind == "track" and SceneTransition.get_gallery_track_id() == item.id

# --- Textos ---

func _update_info() -> void:
	var item = _current()
	if item.is_empty(): return
	var accent: Color = item.color
	var playing = _is_playing(item)
	_title.text = item.title
	_subtitle.text = ("%02d / %02d  ·  %s" % [item.number, _items.size(), item.subtitle]) if not item.get("placeholder", false) else item.subtitle
	if item.get("fresh", false):
		_subtitle.text += "  ·  ¡NUEVA!"
	_subtitle.add_theme_color_override("font_color", accent)
	_desc.text = item.desc
	_vinyl.accent = accent
	_vinyl.queue_redraw()
	_bar_fill.color = accent
	var is_track: bool = item.kind == "track"
	_time_left.visible = is_track
	_time_right.visible = is_track
	_bar_bg.visible = is_track
	if is_track:
		_main_btn.visible = true
		_prev_btn.visible = true
		_next_btn.visible = true
		_main_btn.text = "DETENER" if playing else ("BLOQUEADA" if item.locked else "REPRODUCIR")
		_main_btn.disabled = item.locked
		var info = SceneTransition.gallery_music.stream if playing else GalleryData.track_stream(item.id)
		_time_right.text = _fmt(info.get_length()) if info != null and not item.locked else "--:--"
	else:
		_main_btn.visible = false
		_prev_btn.visible = true
		_next_btn.visible = true
		_time_right.text = "--:--"
	_time_left.text = "0:00"
	_bar_fill.size.x = 0.0
	for key in _zone_buttons:
		var on: bool = key == item.zone
		var zb: Button = _zone_buttons[key]
		var col: Color = GalleryData.zone_info(key).color
		zb.add_theme_color_override("font_color", col if on else UIStyle.COLOR_MUTED)
		zb.add_theme_color_override("font_hover_color", col)
		zb.add_theme_color_override("font_pressed_color", col)
	_set_background(item)

func _fmt(seconds: float) -> String:
	var s = int(seconds)
	return "%d:%02d" % [floori(s / 60.0), s % 60]

func _style_tab(btn: Button, active: bool) -> void:
	var tex = UIStyle.TEX_TAB_ACTIVE if active else TAB_NORMAL
	var hover = UIStyle.TEX_TAB_ACTIVE if active else TAB_HOVER
	btn.add_theme_stylebox_override("normal", UIStyle.nine_slice(tex))
	btn.add_theme_stylebox_override("hover", UIStyle.nine_slice(hover))
	btn.add_theme_stylebox_override("pressed", UIStyle.nine_slice(UIStyle.TEX_TAB_ACTIVE))
	btn.add_theme_color_override("font_color", UIStyle.COLOR_GOLD if active else UIStyle.COLOR_MUTED)
	btn.add_theme_color_override("font_hover_color", UIStyle.COLOR_TEXT)

# --- Fondo: la portada del disco elegido, muy desenfocada y con fundido ---

func _set_background(item: Dictionary) -> void:
	var path: String = item.cover if item.kind == "track" else ""
	if path == _bg_path: return
	_bg_path = path
	_bg_old.texture = _bg_new.texture
	_bg_old.modulate.a = _bg_new.modulate.a
	_bg_new.texture = _blurred(path)
	_bg_new.modulate.a = 0.0
	var t = create_tween()
	t.tween_property(_bg_new, "modulate:a", 1.0, 0.5)
	t.parallel().tween_property(_bg_old, "modulate:a", 0.0, 0.5)

func _blurred(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path): return null
	if _blur_cache.has(path): return _blur_cache[path]
	var src: Texture2D = load(path)
	var img = src.get_image()
	img.resize(40, 40, Image.INTERPOLATE_BILINEAR)
	var tex = ImageTexture.create_from_image(img)
	_blur_cache[path] = tex
	return tex

# --- Escenario ---

func _layout_static() -> void:
	if _info == null: return
	_scale = clampf(size.y * 0.46, 250.0, 340.0) / BASE_SIZE
	var csize = BASE_SIZE * _scale
	_center = Vector2(size.x * 0.5 - 40.0 * _scale, 72.0 + csize * 0.5)
	var info_y = _center.y + csize * 0.5 + 16.0
	_info.position = Vector2(size.x * 0.5 - 500.0, info_y)
	_info.size = Vector2(1000.0, maxf(0.0, size.y - info_y - 8.0))
	_vinyl.size = Vector2(csize * 0.94, csize * 0.94)
	_vinyl.pivot_offset = _vinyl.size * 0.5
	_bar_bg.custom_minimum_size.x = 460.0
	_apply_layout()

func _sample(arr: Array, d: float) -> float:
	var k = int(floor(d))
	if k >= arr.size() - 1:
		return arr[arr.size() - 1]
	return lerpf(arr[k], arr[k + 1], d - k)

func _apply_layout() -> void:
	if _sleeves.is_empty(): return
	for i in _sleeves.size():
		var d = float(i) - _pos
		var ad = absf(d)
		var s = _sample(SIZES, ad) * _scale
		var x = _center.x + signf(d) * _sample(DIST_X, ad) * _scale
		var a = _sample(ALPHAS, ad)
		var sleeve: Control = _sleeves[i]
		sleeve.visible = a > 0.01
		sleeve.size = Vector2(s, s)
		sleeve.position = Vector2(x - s * 0.5, _center.y - s * 0.5)
		sleeve.modulate.a = a
		sleeve.z_index = 10 - int(ad * 2.0)
		sleeve.set_selected(i == _index)
	_place_vinyl()

func _place_vinyl() -> void:
	var item = _current()
	var show_vinyl = not item.is_empty() and item.kind == "track" and not item.locked
	_vinyl.visible = show_vinyl
	if not show_vinyl: return
	var csize = BASE_SIZE * _scale
	var slide = ease(_vinyl_slide, 0.4)
	var cx = _center.x + csize * (0.16 + 0.30 * slide)
	_vinyl.position = Vector2(cx, _center.y) - _vinyl.size * 0.5
	_vinyl.modulate.a = clampf(1.0 - absf(_pos - float(_index)) * 2.0, 0.0, 1.0)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	var item = _current()
	var playing = _is_playing(item)
	var moving = absf(_pos - float(_index)) > 0.0005
	if moving:
		_pos = lerpf(_pos, float(_index), 1.0 - exp(-11.0 * delta))
		if absf(_pos - float(_index)) < 0.002:
			_pos = float(_index)
	_vinyl_slide = move_toward(_vinyl_slide, 1.0 if playing else 0.0, delta * 2.2)
	if playing:
		_vinyl.rotation += delta * TAU * 0.55
		_update_progress()
	if moving or playing or _vinyl_slide > 0.0:
		_apply_layout()

func _update_progress() -> void:
	var music: AudioStreamPlayer = SceneTransition.gallery_music
	if music == null or music.stream == null: return
	var length = music.stream.get_length()
	if length <= 0.0: return
	var t = music.get_playback_position()
	_time_left.text = _fmt(t)
	_bar_fill.size.x = _bar_bg.size.x * clampf(t / length, 0.0, 1.0)
