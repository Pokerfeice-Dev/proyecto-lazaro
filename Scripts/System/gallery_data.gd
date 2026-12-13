extends RefCounted
class_name GalleryData

## Galería de O.M.N.I.A.: pistas del OST y bocetos / arte conceptual.
## Qué hay y cómo se desbloquea vive acá; la ventana (GalleryJukebox) solo lo muestra.
##   - Una pista se desbloquea la primera vez que SUENA en el juego (ver
##     SceneTransition._poll_gallery_music).
##   - Un boceto se desbloquea según su campo "unlock" (ver _sketch_unlocked).
## El progreso es global del jugador: va en user://gallery.json, aparte de los
## slots de guardado, así que no se pierde al cambiar de slot ni al morir.

const SAVE_PATH := "user://gallery.json"

## Los "álbumes": una portada por zona (el menú y el laboratorio comparten la del Turco).
##   cover: portada cuadrada del disco (res://Art/Galeria/)
##   color: acento de la zona en la rocola
const ZONES := [
	{"id": "menu", "name": "Menú y laboratorio", "short": "MENÚ Y LAB", "color": Color("#F4C45E"),
		"cover": "res://Art/Galeria/cover_menu.png"},
	{"id": "z1", "name": "Zona 1: Distrito Asphodel", "short": "ZONA 1", "color": Color("#52D8C6"),
		"cover": "res://Art/Galeria/cover_zona1.png"},
	{"id": "z2", "name": "Zona 2: La Cripta", "short": "ZONA 2", "color": Color("#B98CFF"),
		"cover": "res://Art/Galeria/cover_zona2.png"},
	{"id": "z3", "name": "Zona 3: El Núcleo", "short": "ZONA 3", "color": Color("#FF6A55"),
		"cover": "res://Art/Galeria/cover_zona3.png"},
]

## Las pistas, en el orden en que se muestran en la rocola.
##   id: clave del guardado (no cambiarla una vez publicada)
##   path: stream que tiene que sonar para desbloquearla
##   zone: id del álbum (ver ZONES)
const TRACKS := [
	{"id": "menu_principal", "zone": "menu", "name": "Main Menu Theme", "path": "res://Audio/Music/Menu_Principal.ogg",
		"desc": "El tema de la pantalla de título: arranca con un latido y presenta el motivo de Lázaro."},
	{"id": "laboratorio", "zone": "menu", "name": "Laboratorio Asphodel", "path": "res://Audio/Music/Laboratorio.ogg",
		"desc": "El tema del laboratorio y de O.M.N.I.A., donde Lázaro se prepara antes de cada descenso."},
	{"id": "asphodel_a", "zone": "z1", "name": "Scrap and Ash", "path": "res://Audio/Music/Ost-Batalla_master.ogg",
		"desc": "Tema de combate del Distrito Asphodel. Suena en las salas de la zona 1."},
	{"id": "asphodel_b", "zone": "z1", "name": "Fields of Asphodel", "path": "res://Audio/Music/Asphodel_B.ogg",
		"desc": "Segundo tema del Distrito Asphodel. Cada entrada a la zona elige uno al azar."},
	{"id": "ygor", "zone": "z1", "name": "Shadow Barter (Ygor Theme)", "path": "res://Audio/Music/Ygor_Shop.ogg",
		"desc": "El tema de la tienda de Ygor, entre salas de combate."},
	{"id": "centinela", "zone": "z1", "name": "Genesis Sentinel", "path": "res://Audio/Music/Boss1_Fase1_master.ogg",
		"desc": "Primera fase del Centinela Génesis, el guardián del Distrito Asphodel."},
	{"id": "centinela_2", "zone": "z1", "name": "Fury", "path": "res://Audio/Music/BossFight2.ogg",
		"desc": "Segunda fase del Centinela Génesis: el guardián pierde el control."},
	{"id": "cripta_a", "zone": "z2", "name": "Requiem for Lazaro", "path": "res://Audio/Music/Cripta_A.ogg",
		"desc": "Tema de las galerías de la Cripta."},
	{"id": "cripta_b", "zone": "z2", "name": "Hollow Bells", "path": "res://Audio/Music/Cripta_B_HollowBells.mp3",
		"desc": "Segundo tema de la Cripta (84 BPM): campanas tubulares, cello y coro. El campanero toca a muerto."},
	{"id": "primogenito_1", "zone": "z2", "name": "What Crawl Belows", "path": "res://Audio/Music/Boss2_Fase1.ogg",
		"desc": "Primera fase de El Primogénito, el jefe de la Cripta."},
	{"id": "primogenito_2", "zone": "z2", "name": "The Crypt Awakens", "path": "res://Audio/Music/Boss2_Fase2.ogg",
		"desc": "Segunda fase de El Primogénito: el hambre despierta a la Cripta."},
	{"id": "nucleo_a", "zone": "z3", "name": "The Core Still Beats", "path": "res://Audio/Music/Nucleo_A.mp3",
		"desc": "Primer tema del Núcleo (96 BPM). El motivo de Lázaro y su espejo se responden sobre un latido."},
	{"id": "nucleo_b", "zone": "z3", "name": "El Núcleo B", "path": "res://Audio/Music/Nucleo_B.mp3",
		"desc": "Variación más lenta y oscura del Núcleo (80 BPM, sol menor dórico). En el compás 32 el corazón se salta un latido."},
	{"id": "prometeo_1", "zone": "z3", "name": "Prometeo, fase 1", "path": "res://Audio/Music/Prometeo_Fase1.mp3",
		"desc": "Primera fase del reflejo oscuro de Lázaro (100 BPM, re menor con aire frigio dominante)."},
	{"id": "prometeo_2", "zone": "z3", "name": "Prometeo, fase 2", "path": "res://Audio/Music/Prometeo_Fase2.mp3",
		"desc": "Segunda fase de Prometeo (118 BPM, la menor): bajo rápido, breakdown y pasajes en 3/4."},
]

## Bocetos y arte conceptual. Para sumar uno: poner la imagen en res://Art/Galeria/
## y agregar una línea acá.
##   id: clave del guardado
##   name / desc: lo que se ve en la ficha
##   path: imagen (PNG)
##   unlock: "siempre" | "zona:N" (haber llegado a la zona N) | "codex:categoría:id"
##           (tener esa entrada del códice, p. ej. "codex:enemies:follower")
const SKETCHES := [
]

static var _heard: Dictionary = {}
static var _loaded := false
## Los tests del editor lo apagan para no tocar el guardado real.
static var persist := true
## Pistas desbloqueadas que todavía no se vieron en la galería (marca NUEVA); se guardan.
static var _fresh: Dictionary = {}

# --- Guardado ---

static func _ensure_loaded() -> void:
	if _loaded: return
	_loaded = true
	_heard.clear()
	_fresh.clear()
	if not FileAccess.file_exists(SAVE_PATH): return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file: return
	var json = JSON.parse_string(file.get_as_text())
	if typeof(json) != TYPE_DICTIONARY: return
	var raw = json.get("tracks", [])
	if raw is Array:
		for id in raw:
			_heard[str(id)] = true
	var raw_fresh = json.get("nuevas", [])
	if raw_fresh is Array:
		for id in raw_fresh:
			_fresh[str(id)] = true

static func _save() -> void:
	# la demo del evento no guarda progreso (igual que GameData.save_game)
	if not persist or GameData.event_demo_active: return
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"tracks": _heard.keys(), "nuevas": _fresh.keys()}))

# --- Pistas ---

static func track_for_path(path: String) -> String:
	for t in TRACKS:
		if t.path == path:
			return t.id
	return ""

static func track_info(id: String) -> Dictionary:
	for t in TRACKS:
		if t.id == id:
			return t
	return {}

static func zone_info(zone_id: String) -> Dictionary:
	for z in ZONES:
		if z.id == zone_id:
			return z
	return ZONES[0]

static func is_track_unlocked(id: String) -> bool:
	_ensure_loaded()
	return _heard.has(id)

## Se llama cuando un stream empieza a sonar. Devuelve true si desbloqueó una pista nueva.
static func hear(stream: AudioStream) -> bool:
	if stream == null: return false
	var id = track_for_path(stream.resource_path)
	if id == "": return false
	_ensure_loaded()
	if _heard.has(id): return false
	_heard[id] = true
	_fresh[id] = true
	_save()
	return true

static func unlock_all_tracks() -> void:
	_ensure_loaded()
	for t in TRACKS:
		_heard[t.id] = true
	_save()

static func is_track_new(id: String) -> bool:
	_ensure_loaded()
	return _fresh.has(id)

static func new_track_count() -> int:
	_ensure_loaded()
	return _fresh.size()

static func mark_track_seen(id: String) -> void:
	_ensure_loaded()
	if _fresh.erase(id):
		_save()

static func track_stream(id: String) -> AudioStream:
	for t in TRACKS:
		if t.id == id and ResourceLoader.exists(t.path):
			return load(t.path)
	return null

# --- Bocetos ---

static func _sketch_unlocked(s: Dictionary) -> bool:
	var rule: String = s.get("unlock", "siempre")
	var parts = rule.split(":")
	match parts[0]:
		"zona":
			return GameData.max_reached_level >= int(parts[1]) if parts.size() > 1 else true
		"codex":
			return GameData.is_codex_unlocked(parts[1], parts[2]) if parts.size() > 2 else true
	return true

# --- Discos para la rocola (GalleryJukebox) ---
# Cada disco: id, kind ("track" o "sketch"), number, title, subtitle, desc, cover (ruta), zone,
# color, locked. Lo bloqueado no revela nombre ni descripción.

static func music_items() -> Array:
	var items := []
	var n := 0
	for t in TRACKS:
		n += 1
		var z = zone_info(t.zone)
		var unlocked = is_track_unlocked(t.id)
		items.append({
			"id": t.id, "kind": "track", "number": n, "zone": t.zone, "color": z.color,
			"cover": z.cover, "locked": not unlocked, "fresh": is_track_new(t.id),
			"title": t.name if unlocked else "Pista bloqueada",
			"subtitle": z.name,
			"desc": t.desc if unlocked else "Escucha este tema durante una partida para desbloquearlo.",
		})
	return items

static func sketch_items() -> Array:
	var items := []
	var n := 0
	for s in SKETCHES:
		n += 1
		var unlocked = _sketch_unlocked(s)
		items.append({
			"id": s.id, "kind": "sketch", "number": n, "zone": "", "color": Color("#F4C45E"),
			"cover": s.path if unlocked else "", "locked": not unlocked,
			"title": s.name if unlocked else "Boceto bloqueado",
			"subtitle": "Boceto y arte conceptual",
			"desc": s.get("desc", "") if unlocked else "Sigue avanzando para desbloquear este boceto.",
		})
	return items

## Desbloqueadas / total (pistas y bocetos).
static func progress() -> Vector2i:
	var done = 0
	var total = 0
	for e in music_items() + sketch_items():
		total += 1
		if not e.locked:
			done += 1
	return Vector2i(done, total)
