extends CanvasLayer

var color_rect: ColorRect
var is_transitioning: bool = false
var mainmenu_music: AudioStreamPlayer
var combat_music: AudioStreamPlayer
var level2_music: AudioStreamPlayer
var level3_music: AudioStreamPlayer
var lab_music: AudioStreamPlayer
var gallery_music: AudioStreamPlayer # reproductor de la galeria de OMNIA (ver play_gallery_track)
var teleport_sfx: AudioStreamPlayer

# Cada tanto se revisa que temas estan sonando para desbloquearlos en la galeria de OMNIA
# y para avisar al cartel "Ahora suena" (NowPlayingPopup) cuando cambia el tema.
const GALLERY_POLL_SECONDS := 1.0
var _gallery_track_id := ""
var _announced_id := "" # tema del juego que suena ahora ("" = ninguno)
signal gallery_track_finished
signal track_started(id: String)
signal track_stopped

# Temas de la zona 1 (Distrito Asphodel): cada vez que se entra a la zona suena uno al azar.
var _zone1_tracks: Array[AudioStream] = []

# Temas de la zona 2 (Cripta): cada vez que se entra a la zona suena uno al azar (Cripta_A o Hollow Bells).
var _zone2_tracks: Array[AudioStream] = []

# Ajuste fino de volumen por tema (dB). Los temas nuevos estan masterizados a -14 LUFS y
# Ost-Batalla.ogg anda en -14.9, asi que los bajamos un poco para que suenen parejos.
var _music_trim_db := {
	"res://Audio/Music/Asphodel_B.ogg": -0.9,
	"res://Audio/Music/Ost-Batalla_master.ogg": -0.9,
	"res://Audio/Music/Cripta_A.ogg": -0.9,
	"res://Audio/Music/Cripta_B_HollowBells.mp3": -0.9,
	"res://Audio/Music/Nucleo_A.mp3": -0.9,
	"res://Audio/Music/Nucleo_B.mp3": -0.9,
}

# Zona 3 (El Nucleo): Nucleo_A.mp3 (320 kbps, para que no pierda calidad). El loop vuelve al compas 9:
# 20.0 s + 1105 muestras de retardo del codificador MP3 (44100 Hz), que Godot no descuenta.
const NUCLEO_LOOP_OFFSET := 20.0 + 1105.0 / 44100.0

# Nucleo_B.mp3 (80 BPM): el loop vuelve al compas 9 = 32 tiempos = 24.0 s, con el mismo ajuste del codificador.
const NUCLEO_B_LOOP_OFFSET := 24.0 + 1105.0 / 44100.0

# Temas de la zona 3 (El Nucleo): cada vez que se entra a la zona suena uno al azar (Nucleo_A o Nucleo_B).
var _zone3_tracks: Array[AudioStream] = []

func _ready():
	layer = 120 # Aseguramos que se superponga por encima de cualquier otro CanvasLayer u objeto HUD.
	
	color_rect = ColorRect.new()
	color_rect.color = Color(0, 0, 0, 0)
	color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(color_rect)
	
	var cursor = load("res://Art/Mouse/Shoot_sight.png")
	if cursor:
		Input.set_custom_mouse_cursor(cursor, Input.CURSOR_ARROW, cursor.get_size() / 2)
		
	mainmenu_music = AudioStreamPlayer.new()
	# Tema del menu principal (motivo de Lazaro). Reemplaza a sn2.ogg; los dos andan en -14 LUFS.
	mainmenu_music.stream = preload("res://Audio/Music/Menu_Principal.ogg")
	mainmenu_music.volume_db = -3.0
	mainmenu_music.bus = "Music" # esta es la música que realmente suena en el menú, tenía que ir en su propio bus
	add_child(mainmenu_music)

	_zone1_tracks = [
		preload("res://Audio/Music/Ost-Batalla_master.ogg"), # remasterizado (EQ + master a -14 LUFS); el original queda en el proyecto
		preload("res://Audio/Music/Asphodel_B.ogg"),
	]
	combat_music = AudioStreamPlayer.new()
	combat_music.stream = _zone1_tracks[0]
	combat_music.volume_db = -5.0
	combat_music.bus = "Music"
	add_child(combat_music)

	# Zona 2 (Level2_Room*): tema de la Cripta. Reemplaza al placeholder de BossFight2.
	level2_music = AudioStreamPlayer.new()
	_zone2_tracks = [
		preload("res://Audio/Music/Cripta_A.ogg"),
		preload("res://Audio/Music/Cripta_B_HollowBells.mp3"), # 320 kbps; termina en fade-out y vuelve al compas 1
	]
	level2_music.stream = _zone2_tracks[0]
	level2_music.volume_db = -5.0 + _get_music_trim(level2_music)
	level2_music.bus = "Music"
	add_child(level2_music)

	# Zona 3 (Level3_Room*): tema de El Nucleo. Si el archivo no esta, la zona queda en silencio.
	level3_music = AudioStreamPlayer.new()
	for path in ["res://Audio/Music/Nucleo_A.mp3", "res://Audio/Music/Nucleo_B.mp3"]:
		if ResourceLoader.exists(path):
			_zone3_tracks.append(load(path))
	if not _zone3_tracks.is_empty():
		level3_music.stream = _zone3_tracks[0]
	level3_music.volume_db = -5.0 + _get_music_trim(level3_music)
	level3_music.bus = "Music"
	add_child(level3_music)

	# Lab y Omnia (Core_Upgrade_Room) comparten tema: vive aca y no en cada escena,
	# asi no se reinicia al ir y volver entre las dos salas.
	lab_music = AudioStreamPlayer.new()
	lab_music.stream = preload("res://Audio/Music/Laboratorio.ogg")
	lab_music.volume_db = -5.0
	lab_music.bus = "Music"
	add_child(lab_music)

	# La musica sigue sonando aunque el juego este en pausa (inventario, opciones, popups).
	for music in [mainmenu_music, combat_music, level2_music, level3_music, lab_music]:
		music.process_mode = Node.PROCESS_MODE_ALWAYS

	# Galeria de OMNIA: suena por el mismo bus de musica, pero sin loop propio ni filtros de combate.
	gallery_music = AudioStreamPlayer.new()
	gallery_music.bus = "Music"
	gallery_music.process_mode = Node.PROCESS_MODE_ALWAYS
	gallery_music.finished.connect(_on_gallery_music_finished)
	add_child(gallery_music)

	var poll = Timer.new()
	poll.wait_time = GALLERY_POLL_SECONDS
	poll.autostart = true
	poll.process_mode = Node.PROCESS_MODE_ALWAYS
	poll.timeout.connect(_poll_gallery_music)
	add_child(poll)
	add_child(NowPlayingPopup.new())

	teleport_sfx = AudioStreamPlayer.new()
	teleport_sfx.stream = preload("res://Audio/Sfx/Teleport/Teleport.wav")
	teleport_sfx.bus = "SFX"
	add_child(teleport_sfx)
	
	_setup_loops()
	_setup_audio_effects()
	
	# Manejar música inicial basada en la escena actual
	_handle_scene_music(get_tree().current_scene.scene_file_path)

var music_lpf: AudioEffectLowPassFilter = null
var music_eq: AudioEffectEQ6 = null
var _adaptive_music_tween: Tween = null
var _is_in_combat_mode: bool = true
var _muffle_lpf: AudioEffectLowPassFilter = null
var _muffle_tween: Tween = null

func _setup_audio_effects() -> void:
	var music_bus_idx = AudioServer.get_bus_index("Music")
	if music_bus_idx == -1: return
	music_lpf = _find_or_create_lpf(music_bus_idx)
	music_eq = _find_or_create_eq(music_bus_idx)
	_muffle_lpf = _create_muffle_lpf(music_bus_idx)

# Filtro aparte del de combate para el efecto "embotellado" de los menus (inventario, opciones).
# Va separado para no pisar el estado de combate/sala limpia.
func _create_muffle_lpf(bus_idx: int) -> AudioEffectLowPassFilter:
	var lpf = AudioEffectLowPassFilter.new()
	lpf.cutoff_hz = 20500.0
	lpf.resonance = 0.8
	lpf.db = AudioEffectFilter.FILTER_12DB
	AudioServer.add_bus_effect(bus_idx, lpf)
	return lpf

# Embotella la musica mientras hay un menu abierto encima del juego. Corre aunque el juego este pausado.
func set_menu_muffle(active: bool) -> void:
	if not _muffle_lpf: return
	if _muffle_tween and _muffle_tween.is_valid():
		_muffle_tween.kill()
	_muffle_tween = create_tween()
	_muffle_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var target = 700.0 if active else 20500.0
	var duration = 0.35 if active else 0.5
	_muffle_tween.tween_property(_muffle_lpf, "cutoff_hz", target, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _find_or_create_lpf(bus_idx: int) -> AudioEffectLowPassFilter:
	var count = AudioServer.get_bus_effect_count(bus_idx)
	for i in range(count):
		var effect = AudioServer.get_bus_effect(bus_idx, i)
		if effect is AudioEffectLowPassFilter:
			return effect as AudioEffectLowPassFilter
	var new_lpf = AudioEffectLowPassFilter.new()
	new_lpf.cutoff_hz = 20500.0
	new_lpf.resonance = 0.5
	new_lpf.db = AudioEffectFilter.FILTER_12DB
	AudioServer.add_bus_effect(bus_idx, new_lpf)
	return new_lpf

func _find_or_create_eq(bus_idx: int) -> AudioEffectEQ6:
	var count = AudioServer.get_bus_effect_count(bus_idx)
	for i in range(count):
		var effect = AudioServer.get_bus_effect(bus_idx, i)
		if effect is AudioEffectEQ6:
			return effect as AudioEffectEQ6
	var new_eq = AudioEffectEQ6.new()
	AudioServer.add_bus_effect(bus_idx, new_eq)
	return new_eq

func set_combat_mode(in_combat: bool, immediate: bool = false) -> void:
	if _is_in_combat_mode == in_combat and not immediate: return
	_is_in_combat_mode = in_combat
	
	if _adaptive_music_tween and _adaptive_music_tween.is_valid():
		_adaptive_music_tween.kill()
		
	if immediate:
		_apply_immediate_music_state(in_combat)
		return
		
	_tween_music_state(in_combat)

func _apply_immediate_music_state(in_combat: bool) -> void:
	var target_cutoff = 20500.0 if in_combat else 850.0
	var target_vol = -5.0 if in_combat else -9.0
	var kick_gain = 3.5 if in_combat else -1.5
	var snare_gain = 2.5 if in_combat else -2.0
	var snap_gain = 1.5 if in_combat else -2.5
	
	_set_music_cutoff(target_cutoff)
	_set_music_volume(target_vol)
	_set_eq_gains(kick_gain, snare_gain, snap_gain)

func _set_music_cutoff(cutoff: float) -> void:
	if not music_lpf: return
	music_lpf.cutoff_hz = cutoff

func _set_music_volume(vol_db: float) -> void:
	if combat_music: combat_music.volume_db = vol_db + _get_music_trim(combat_music)
	if level2_music: level2_music.volume_db = vol_db + _get_music_trim(level2_music)
	if level3_music: level3_music.volume_db = vol_db + _get_music_trim(level3_music)

func _get_music_trim(player: AudioStreamPlayer) -> float:
	if not player or not player.stream:
		return 0.0
	return _music_trim_db.get(player.stream.resource_path, 0.0)

func _set_eq_gains(kick: float, snare: float, snap: float) -> void:
	if not music_eq: return
	music_eq.set_band_gain_db(1, kick)
	music_eq.set_band_gain_db(2, snare)
	music_eq.set_band_gain_db(4, snap)

func _tween_music_state(in_combat: bool) -> void:
	var duration = 0.85 if in_combat else 1.6
	var trans = Tween.TRANS_QUAD if in_combat else Tween.TRANS_SINE
	var target_cutoff = 20500.0 if in_combat else 850.0
	var target_vol = -5.0 if in_combat else -9.0
	var kick_gain = 3.5 if in_combat else -1.5
	var snare_gain = 2.5 if in_combat else -2.0
	var snap_gain = 1.5 if in_combat else -2.5
	
	_adaptive_music_tween = create_tween().set_parallel(true)
	_tween_cutoff(_adaptive_music_tween, target_cutoff, duration, trans)
	_tween_volume(_adaptive_music_tween, target_vol, duration, trans)
	_tween_eq(_adaptive_music_tween, kick_gain, snare_gain, snap_gain, duration, trans)

func _tween_cutoff(t: Tween, target_cutoff: float, duration: float, trans: Tween.TransitionType) -> void:
	if not music_lpf: return
	t.tween_property(music_lpf, "cutoff_hz", target_cutoff, duration).set_trans(trans).set_ease(Tween.EASE_OUT)

func _tween_volume(t: Tween, target_vol: float, duration: float, trans: Tween.TransitionType) -> void:
	if combat_music:
		t.tween_property(combat_music, "volume_db", target_vol + _get_music_trim(combat_music), duration).set_trans(trans).set_ease(Tween.EASE_OUT)
	if level2_music:
		t.tween_property(level2_music, "volume_db", target_vol + _get_music_trim(level2_music), duration).set_trans(trans).set_ease(Tween.EASE_OUT)
	if level3_music:
		t.tween_property(level3_music, "volume_db", target_vol + _get_music_trim(level3_music), duration).set_trans(trans).set_ease(Tween.EASE_OUT)

func _tween_eq(t: Tween, kick: float, snare: float, snap: float, duration: float, trans: Tween.TransitionType) -> void:
	if not music_eq: return
	t.tween_method(_tween_eq_band.bind(1), music_eq.get_band_gain_db(1), kick, duration).set_trans(trans).set_ease(Tween.EASE_OUT)
	t.tween_method(_tween_eq_band.bind(2), music_eq.get_band_gain_db(2), snare, duration).set_trans(trans).set_ease(Tween.EASE_OUT)
	t.tween_method(_tween_eq_band.bind(4), music_eq.get_band_gain_db(4), snap, duration).set_trans(trans).set_ease(Tween.EASE_OUT)

func _tween_eq_band(val: float, band: int) -> void:
	if not music_eq: return
	music_eq.set_band_gain_db(band, val)

func _setup_loops() -> void:
	_set_stream_loop(mainmenu_music)
	_set_stream_loop(level2_music)
	for track in _zone2_tracks:
		if track:
			track.loop = true
	for track in _zone3_tracks:
		if track:
			track.loop = true
			if track is AudioStreamMP3:
				(track as AudioStreamMP3).loop_offset = NUCLEO_B_LOOP_OFFSET if track.resource_path.ends_with("Nucleo_B.mp3") else NUCLEO_LOOP_OFFSET
	_set_stream_loop(lab_music)
	for track in _zone1_tracks:
		if track:
			track.loop = true

func _set_stream_loop(player: AudioStreamPlayer) -> void:
	if not player:
		return
	if not player.stream:
		return
	player.stream.loop = true

# Elige al azar uno de los temas de la zona 1 y le aplica el volumen del modo actual.
func _pick_zone1_track() -> void:
	if _zone1_tracks.is_empty():
		return
	combat_music.stream = _zone1_tracks.pick_random()
	var base_vol = -5.0 if _is_in_combat_mode else -9.0
	combat_music.volume_db = base_vol + _get_music_trim(combat_music)

# Elige al azar uno de los temas de la zona 2 y le aplica el volumen del modo actual.
func _pick_zone2_track() -> void:
	if _zone2_tracks.is_empty():
		return
	level2_music.stream = _zone2_tracks.pick_random()
	var base_vol = -5.0 if _is_in_combat_mode else -9.0
	level2_music.volume_db = base_vol + _get_music_trim(level2_music)

# Elige al azar uno de los temas de la zona 3 y le aplica el volumen del modo actual.
func _pick_zone3_track() -> void:
	if _zone3_tracks.is_empty():
		return
	level3_music.stream = _zone3_tracks.pick_random()
	var base_vol = -5.0 if _is_in_combat_mode else -9.0
	level3_music.volume_db = base_vol + _get_music_trim(level3_music)

# --- Galeria de OMNIA ---

func _game_music_players() -> Array:
	return [mainmenu_music, combat_music, level2_music, level3_music, lab_music]

# Desbloquea en la galeria todo tema que este sonando: los de este nodo y los de la
# escena actual (jefes, tienda de Ygor, cambios de fase), sin tocar cada sala.
func _poll_gallery_music() -> void:
	var game_id := ""
	for player in _game_music_players():
		if player and player.playing and player.stream:
			GalleryData.hear(player.stream)
			if game_id == "":
				game_id = GalleryData.track_for_path(player.stream.resource_path)
	var scene_id := ""
	var scene = get_tree().current_scene
	if scene != null:
		for node in scene.find_children("*", "AudioStreamPlayer", true, false):
			var scene_player = node as AudioStreamPlayer
			if scene_player.playing and scene_player.stream:
				GalleryData.hear(scene_player.stream)
				if scene_id == "":
					scene_id = GalleryData.track_for_path(scene_player.stream.resource_path)
	# la música de jefe (está en la sala) gana sobre la de la zona
	_announce_track(scene_id if scene_id != "" else game_id)

# Avisa cuando empieza otro tema del juego (o se corta la música).
func _announce_track(id: String) -> void:
	if _gallery_track_id != "":
		return # está sonando desde la galería: la propia ventana lo muestra
	if id == _announced_id:
		return
	_announced_id = id
	if id == "":
		track_stopped.emit()
	else:
		track_started.emit(id)

# Id del tema del juego que está sonando ("" = ninguno).
func get_current_track_id() -> String:
	return _announced_id

func get_gallery_track_id() -> String:
	return _gallery_track_id

# Reproduce una pista de la galeria: la musica del juego queda en pausa (no se reinicia)
# y se abre el filtro de los menus para que se escuche limpia.
func play_gallery_track(id: String) -> bool:
	var stream = GalleryData.track_stream(id)
	if stream == null or not GalleryData.is_track_unlocked(id):
		return false
	_gallery_track_id = id
	for player in _game_music_players():
		if player:
			player.stream_paused = true
	gallery_music.stream = stream
	gallery_music.volume_db = -5.0 + _music_trim_db.get(stream.resource_path, 0.0)
	gallery_music.play()
	set_menu_muffle(false)
	return true

# restore_muffle=false al cerrar la ventana (ahi el filtro lo maneja el propio cierre).
func stop_gallery_track(restore_muffle: bool = true) -> void:
	if _gallery_track_id == "":
		return
	_gallery_track_id = ""
	gallery_music.stop()
	for player in _game_music_players():
		if player:
			player.stream_paused = false
	if restore_muffle:
		set_menu_muffle(true)

func _on_gallery_music_finished() -> void:
	if _gallery_track_id == "":
		return
	stop_gallery_track()
	gallery_track_finished.emit()

func play_teleport_sound() -> void:
	if teleport_sfx:
		teleport_sfx.play()

func play_main_music() -> void:
	if combat_music.playing:
		combat_music.stop()
	if not mainmenu_music.playing:
		mainmenu_music.play()

func stop_main_music() -> void:
	if mainmenu_music.playing:
		mainmenu_music.stop()

func play_combat_music() -> void:
	if mainmenu_music.playing:
		mainmenu_music.stop()
	if not combat_music.playing:
		_pick_zone1_track()
		combat_music.play()

func stop_combat_music() -> void:
	if combat_music.playing:
		combat_music.stop()

func play_level2_music() -> void:
	if mainmenu_music.playing:
		mainmenu_music.stop()
	if combat_music.playing:
		combat_music.stop()
	if not level2_music.playing:
		_pick_zone2_track()
		level2_music.play()

func stop_level2_music() -> void:
	if level2_music.playing:
		level2_music.stop()

func play_level3_music() -> void:
	if not level3_music or not level3_music.stream:
		return
	if mainmenu_music.playing:
		mainmenu_music.stop()
	if combat_music.playing:
		combat_music.stop()
	if level2_music.playing:
		level2_music.stop()
	if not level3_music.playing:
		_pick_zone3_track()
		level3_music.play()

func stop_level3_music() -> void:
	if level3_music and level3_music.playing:
		level3_music.stop()

# Si ya esta sonando (por ejemplo al pasar del lab a Omnia y volver) no se reinicia.
func play_lab_music() -> void:
	stop_main_music()
	stop_combat_music()
	stop_level2_music()
	stop_level3_music()
	if not lab_music.playing:
		lab_music.play()

func stop_lab_music() -> void:
	if lab_music.playing:
		lab_music.stop()

func _handle_scene_music(path: String) -> void:
	var scene_name = path.get_file().to_lower()
	
	if "lab_room" in scene_name or "core_upgrade" in scene_name:
		play_lab_music()
		# El tema del lab va por el bus Music: si venimos de una sala ya limpia el filtro
		# pasabajos queda cerrado y el lab sonaria apagado, asi que lo abrimos al entrar.
		set_combat_mode(true, true)
		return
	stop_lab_music()
	# La musica de la zona 3 solo suena dentro de la zona 3; cualquier otra escena la corta.
	if not "level3_room" in scene_name:
		stop_level3_music()
	if "mainmenu" in scene_name or "newgame" in scene_name:
		play_main_music()
		stop_combat_music()
		stop_level2_music()
	elif "ygor" in scene_name or "debug_scene" in scene_name:
		stop_main_music()
		stop_combat_music()
		stop_level2_music()
	elif "bossfight" in scene_name or "boss_fight" in scene_name:
		stop_main_music()
		stop_combat_music()
		stop_level2_music()
	elif "level2_room" in scene_name:
		play_level2_music()
		stop_main_music()
	elif "level1_room" in scene_name:
		play_combat_music()
		stop_main_music()
		stop_level2_music()
	elif "level3_room" in scene_name:
		# Zona 3 (El Núcleo): Nucleo_A. Si no se pudo cargar, play_level3_music no hace nada.
		stop_main_music()
		stop_combat_music()
		stop_level2_music()
		play_level3_music()

func change_scene_through_portal(path: String, screen_origin: Vector2) -> void:
	if is_transitioning: return
	var packed = load(path) as PackedScene
	if not packed: return
	is_transitioning = true
	await RenderingServer.frame_post_draw
	var snapshot := ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	var overlay := TextureRect.new()
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.texture = snapshot
	overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Art/Effects/portal_reveal.gdshader")
	var view_size := get_viewport().get_visible_rect().size
	mat.set_shader_parameter("center", screen_origin / view_size)
	mat.set_shader_parameter("aspect", view_size.x / view_size.y)
	overlay.material = mat
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var was_paused := get_tree().paused
	get_tree().paused = true
	var error := get_tree().change_scene_to_packed(packed)
	if error != OK:
		get_tree().paused = was_paused
		overlay.queue_free()
		is_transitioning = false
		return
	await get_tree().scene_changed
	await get_tree().process_frame
	await get_tree().process_frame
	_handle_scene_music(path)
	var wave := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	wave.tween_method(func(value: float): mat.set_shader_parameter("progress", value), 0.0, 1.0, 1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await wave.finished
	overlay.queue_free()
	get_tree().paused = was_paused
	is_transitioning = false

func change_scene(path: String) -> void:
	if is_transitioning:
		return
		
	is_transitioning = true
	_handle_scene_music(path)
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP # Evitamos interacciones mientras cambia la escena
	
	# Fade out
	var tween = create_tween()
	tween.tween_property(color_rect, "color", Color(0, 0, 0, 1), 0.5)
	await tween.finished
	
	get_tree().change_scene_to_file(path)
	
	# Esperar un momento a que esté cargada
	await get_tree().create_timer(0.1).timeout
	
	# Fade in
	tween = create_tween()
	tween.tween_property(color_rect, "color", Color(0, 0, 0, 0), 0.5)
	await tween.finished
	
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false
