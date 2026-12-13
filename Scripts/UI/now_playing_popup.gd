extends CanvasLayer
class_name NowPlayingPopup

## Cartel "Ahora suena" (al estilo de las versiones nuevas de Minecraft): muestra el nombre
## del tema que está sonando con la portada de su zona. Lo crea SceneTransition y se maneja
## con la opción Audio > "Cartel de canción":
##   0 desactivado · 1 aparece unos segundos y se va · 2 fijo mientras suena el tema.
## SceneTransition avisa con track_started / track_stopped.

const FONT_TITLE := preload("res://Art/Fonts/Dekatron-SemiBold.otf")
const SIZE := Vector2(380, 92)
const MARGIN := 28.0
const SHOW_SECONDS := 5.0
const SLIDE_SECONDS := 0.45

var _panel: PanelContainer
var _cover: TextureRect
var _title: Label
var _subtitle: Label
var _frame_style: StyleBoxFlat
var _tween: Tween
var _shown_id := ""
var _head: Label

func _init() -> void:
	layer = 150
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	_build()
	_panel.visible = false
	SceneTransition.track_started.connect(_on_track_started)
	SceneTransition.track_stopped.connect(_on_track_stopped)
	GameSettings.setting_changed.connect(_on_setting_changed)

func _mode() -> int:
	return int(GameSettings.get_value("audio", "cartel_cancion"))

func _build() -> void:
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.custom_minimum_size = SIZE
	_panel.size = SIZE
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var box = StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.07, 0.1, 0.92)
	box.set_corner_radius_all(6)
	box.set_border_width_all(2)
	box.border_color = UIStyle.COLOR_TEAL
	box.content_margin_left = 10
	box.content_margin_right = 16
	box.content_margin_top = 10
	box.content_margin_bottom = 10
	_frame_style = box
	_panel.add_theme_stylebox_override("panel", box)
	add_child(_panel)

	var row = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 14)
	_panel.add_child(row)

	_cover = TextureRect.new()
	_cover.custom_minimum_size = Vector2(72, 72)
	_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cover.stretch_mode = TextureRect.STRETCH_SCALE
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_cover)

	var texts = VBoxContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	texts.add_theme_constant_override("separation", 2)
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)

	_head = Label.new()
	_head.text = "AHORA SUENA"
	_head.add_theme_font_size_override("font_size", 13)
	_head.add_theme_color_override("font_color", UIStyle.COLOR_GOLD)
	texts.add_child(_head)

	_title = Label.new()
	_title.add_theme_font_override("font", FONT_TITLE)
	_title.add_theme_font_size_override("font_size", 21)
	_title.add_theme_color_override("font_color", UIStyle.COLOR_TEXT)
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	texts.add_child(_title)

	_subtitle = Label.new()
	_subtitle.add_theme_font_size_override("font_size", 14)
	_subtitle.add_theme_color_override("font_color", UIStyle.COLOR_MUTED)
	texts.add_child(_subtitle)

func _shown_position() -> Vector2:
	var view = get_viewport().get_visible_rect().size
	return Vector2(MARGIN, view.y - SIZE.y - MARGIN)

func _hidden_position() -> Vector2:
	return Vector2(-SIZE.x - 40.0, _shown_position().y)

func _on_track_started(id: String) -> void:
	if _mode() == 0:
		return
	_show(id)

func _on_track_stopped() -> void:
	if _mode() == 2:
		_hide()

func _on_setting_changed(_section: String, key: String, _value: Variant) -> void:
	if key != "cartel_cancion":
		return
	match _mode():
		0:
			_hide()
		2:
			var id = SceneTransition.get_current_track_id()
			if id != "":
				_show(id)

func _show(id: String) -> void:
	var info = GalleryData.track_info(id)
	if info.is_empty():
		return
	var zone = GalleryData.zone_info(info.zone)
	_shown_id = id
	_head.text = "PISTA NUEVA · AHORA SUENA" if GalleryData.is_track_new(id) else "AHORA SUENA"
	_title.text = info.name
	_subtitle.text = zone.name
	_frame_style.border_color = zone.color
	_cover.texture = load(zone.cover) if ResourceLoader.exists(zone.cover) else null
	if _tween:
		_tween.kill()
	_panel.visible = true
	_panel.position = _hidden_position()
	_tween = create_tween()
	_tween.tween_property(_panel, "position", _shown_position(), SLIDE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _mode() == 1:
		_tween.tween_interval(SHOW_SECONDS)
		_tween.tween_property(_panel, "position", _hidden_position(), SLIDE_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		_tween.tween_callback(_on_hidden)

func _hide() -> void:
	if not _panel.visible:
		return
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, "position", _hidden_position(), SLIDE_SECONDS).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_on_hidden)

func _on_hidden() -> void:
	_panel.visible = false
	_shown_id = ""
