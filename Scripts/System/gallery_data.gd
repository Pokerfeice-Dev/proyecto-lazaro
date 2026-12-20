extends RefCounted
class_name GalleryData

## Galería de O.M.N.I.A.: pistas del OST y bocetos / arte conceptual.
## Qué hay y cómo se desbloquea vive acá; la ventana (GalleryJukebox) solo lo muestra.
##   - Una pista se desbloquea la primera vez que SUENA en el juego (ver
##     SceneTransition._poll_gallery_music).
##   - Un boceto se desbloquea según su campo "unlock" (ver _sketch_unlocked); los de
##     misión cuentan bajas de enemigos, que se guardan acá (register_kill).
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
	{"id": "prometeo_1", "zone": "z3", "name": "Doctrine of Cold Fire", "path": "res://Audio/Music/Prometeo_Fase1.mp3",
		"desc": "Primera fase del reflejo oscuro de Lázaro (98 BPM, re menor con aire frigio dominante). Entre el órgano de Prometeo se cuela por primera vez el motivo de Lázaro."},
	{"id": "prometeo_2", "zone": "z3", "name": "Requiem for Prometheus", "path": "res://Audio/Music/Prometeo_Fase2.mp3",
		"desc": "Segunda fase de Prometeo (148 BPM, la menor): el motivo de Lázaro y su espejo luchan hasta que gana el primero."},
]

## Bocetos y arte conceptual. Para sumar uno: poner la imagen en res://Art/Galeria/
## y agregar una línea acá.
##   id: clave del guardado
##   name / desc: lo que se ve en la ficha
##   path: imagen (PNG)
##   unlock: "siempre" | "zona:N" (haber llegado a la zona N) | "codex:categoría:id"
##           (tener esa entrada del códice, p. ej. "codex:enemies:follower") | misiones:
##           "mision:kills:<id de enemigo>:N" (N bajas de ese enemigo, p. ej.
##           "mision:kills:follower:50" = 50 Perros Mecánicos), "mision:total:N" (N bajas de
##           cualquier enemigo), "mision:muertes:N" (haber caído N veces),
##           "mision:arma:<id>:N" (N bajas con esa arma cuerpo a cuerpo, p. ej. hacha),
##           "mision:cofres:<tipo>:N" (N cofres abiertos de ese tipo: normal, locked, trap),
##           "mision:cofres_todos:N" (N de cada uno de los tres tipos) o
##           "mision:sinergia:<id>" (haber activado esa sinergia).
##   mision: (solo misiones) el texto que se ve mientras está bloqueado, sin el progreso
##           (se le agrega "· 12 / 50" solo).
const SKETCHES := [
	{"id": "lazaro_boceto", "name": "Lázaro, boceto", "path": "res://Art/Galeria/boceto_lazaro.png",
		"desc": "Primer boceto entintado de Lázaro: la gorra con antiparras, la costura que le cruza la cara. Arte del Turco.",
		"unlock": "mision:total:10", "mision": "Derrota a 10 enemigos"},
	{"id": "frankengun_boceto", "name": "Franken-Gun, boceto", "path": "res://Art/Galeria/boceto_frankengun.png",
		"desc": "Lázaro levantando el arma que le da nombre al juego. Boceto del Turco sobre fondo amarillo.",
		"unlock": "mision:total:50", "mision": "Derrota a 50 enemigos"},
	{"id": "lazaro_jaula", "name": "Lázaro tras los barrotes", "path": "res://Art/Galeria/boceto_lazaro_jaula.jpg",
		"desc": "Ilustración a color de Lázaro encerrado en su celda del laboratorio. Arte del Turco.",
		"unlock": "mision:muertes:3", "mision": "Cae 3 veces en combate"},
	{"id": "frankengun_color", "name": "Franken-Gun, arte promocional", "path": "res://Art/Galeria/boceto_frankengun_color.png",
		"desc": "Lázaro en plena carrera con la Franken-Gun: el arte promocional con el logo del juego. Del Turco.",
		"unlock": "mision:total:200", "mision": "Derrota a 200 enemigos"},
	{"id": "concept_carpintero", "name": "Carpenter, concept art", "path": "res://Art/Galeria/concept_carpintero.jpg",
		"desc": "El obrero con su pistola de clavos. Hoja de diseño: cuerpo, cara y arma.",
		"unlock": "mision:kills:shooter:25", "mision": "Derrota a 25 Carpenters"},
	{"id": "concept_mecha", "name": "Mecha, concept art", "path": "res://Art/Galeria/concept_mecha.jpg",
		"desc": "El enemigo tanque, con la garra de grúa y la mezcladora de cemento. Sin tripulante encima: queda mejor simple para el pixel art.",
		"unlock": "mision:kills:tank:25", "mision": "Derrota a 25 Mechas"},
	{"id": "concept_delivery", "name": "Delivery, concept art", "path": "res://Art/Galeria/concept_delivery.jpg",
		"desc": "El repartidor de Fast Goods y su moto con torreta.",
		"unlock": "mision:kills:turret:25", "mision": "Derrota a 25 Deliveries"},
	{"id": "concept_robo_abeja", "name": "Robo-Abeja, concept art", "path": "res://Art/Galeria/concept_robo_abeja.jpg",
		"desc": "La abeja mecánica de la zona 1, con alas facetadas y aguijón de metal.",
		"unlock": "mision:kills:charger:25", "mision": "Derrota a 25 Robo-Abejas"},
	{"id": "concept_apicultora", "name": "Apicultora, concept art", "path": "res://Art/Galeria/concept_apicultora.jpg",
		"desc": "La apicultora antes de que las abejas se la llevaran: sombrero, uniforme y las picaduras en la mano.",
		"unlock": "mision:kills:spawner:25", "mision": "Derrota a 25 Apicultoras"},
	{"id": "concept_kamikaze", "name": "Kamikaze, concept art", "path": "res://Art/Galeria/concept_kamikaze.jpg",
		"desc": "El perro explosivo: un barril sobre el lomo y el hocico amordazado.",
		"unlock": "mision:kills:kamikaze:25", "mision": "Derrota a 25 Kamikazes"},
	{"id": "concept_boss1", "name": "Centinela Génesis, rediseño", "path": "res://Art/Galeria/concept_boss1_centinela.jpg",
		"desc": "El guardián del Distrito Asphodel, rediseñado: patas de araña y una cabeza de calavera con espinas.",
		"unlock": "mision:kills:boss:1", "mision": "Derrota al Centinela Génesis"},
	{"id": "concept_apicultora_muerta", "name": "Apicultora muerta, concept art", "path": "res://Art/Galeria/concept_apicultora_muerta.jpg",
		"desc": "La apicultora de la Cripta: el cuerpo abierto de lado a lado y el rostro cubierto.",
		"unlock": "mision:kills:crypt_dead_beekeeper:25", "mision": "Derrota a 25 Apicultoras muertas"},
	{"id": "concept_ojo_torreta", "name": "Ojo torreta, concept art", "path": "res://Art/Galeria/concept_ojo_torreta.jpg",
		"desc": "La torreta láser de la Cripta, una cabeza de bestia sobre una base de patas.",
		"unlock": "mision:kills:crypt_laser_eye:25", "mision": "Derrota a 25 Ojos torreta"},
	{"id": "concept_trooper", "name": "Trooper, concept art", "path": "res://Art/Galeria/concept_trooper.jpg",
		"desc": "El soldado de la Cripta que dispara tres veces seguidas: casco, visor y armadura.",
		"unlock": "mision:kills:crypt_death_squad:25", "mision": "Derrota a 25 Troopers"},
	{"id": "concept_trooper_v2", "name": "Trooper, rediseño", "path": "res://Art/Galeria/concept_trooper_v2.jpg",
		"desc": "La segunda versión del trooper: más simple y menos cargada.",
		"unlock": "mision:kills:crypt_death_squad:50", "mision": "Derrota a 50 Troopers"},
	{"id": "concept_cofre_normal", "name": "Cápsula Gravito, concept art", "path": "res://Art/Galeria/concept_cofre_normal.jpg",
		"desc": "La cápsula del cofre normal: se abre directo, sin sorpresas.",
		"unlock": "mision:cofres:normal:10", "mision": "Abre 10 cofres normales"},
	{"id": "concept_cofres", "name": "Cofres, concept art", "path": "res://Art/Galeria/concept_cofres.jpg",
		"desc": "Las tres cápsulas: Gravito (normal), Midas (de pago) y Tántalo (de evento, con pinchos y enemigos).",
		"unlock": "mision:cofres_todos:10", "mision": "Abre 10 cofres de cada tipo: normal, de pago y de evento"},
	{"id": "concept_hacha", "name": "Hacha, concept art", "path": "res://Art/Galeria/concept_hacha.jpg",
		"desc": "El hacha con la hoja en forma de pico de plaga, el caño y los huesos de la empuñadura. Dos versiones del filo.",
		"unlock": "mision:arma:hacha:100", "mision": "Derrota a 100 enemigos con el hacha"},
	{"id": "concept_sinergia_moto", "name": "Roadkill, concept art", "path": "res://Art/Galeria/concept_sinergia_moto.jpg",
		"desc": "La pistola de la sinergia Roadkill, hecha con piezas de moto.",
		"unlock": "mision:sinergia:roadkill", "mision": "Activa la sinergia Roadkill"},
	{"id": "concept_relampago", "name": "The Bride, concept art", "path": "res://Art/Galeria/concept_sinergia_relampago.jpg",
		"desc": "La pistola de la sinergia The Bride, en line art: un diseño pensado para cambiar después las partes del arma.",
		"unlock": "mision:sinergia:relampago", "mision": "Activa la sinergia The Bride"},
	{"id": "concept_mente_colmena", "name": "Mente Colmena, concept art", "path": "res://Art/Galeria/concept_sinergia_mente_colmena.jpg",
		"desc": "La pistola de la sinergia Mente Colmena: un cerebro con electrodos y una cabeza humana.",
		"unlock": "mision:sinergia:pistola_mente_colmena", "mision": "Activa la sinergia Mente Colmena"},
	{"id": "sticker_1", "name": "Lázaro, sticker (1.º diseño)", "path": "res://Art/Galeria/boceto_sticker_1.jpg",
		"desc": "Primer diseño de sticker: Lázaro sentado, con una mariposa en la mano.",
		"unlock": "mision:total:100", "mision": "Derrota a 100 enemigos"},
	{"id": "sticker_2", "name": "Lázaro, sticker (2.º diseño)", "path": "res://Art/Galeria/boceto_sticker_2.jpg",
		"desc": "Segundo diseño de sticker: Lázaro a la carrera con una calavera en la mano.",
		"unlock": "mision:total:300", "mision": "Derrota a 300 enemigos"},
	{"id": "lazaro_promo", "name": "Lázaro, arte promocional", "path": "res://Art/Galeria/boceto_lazaro_promo.jpg",
		"desc": "El arte promocional con Lázaro redibujado, sobre un fondo de engranajes.",
		"unlock": "mision:total:500", "mision": "Derrota a 500 enemigos"},
	{"id": "limites", "name": "El diseño definitivo de los límites", "path": "res://Art/Galeria/concept_limites.jpg",
		"desc": "Después de mil enemigos, el momento de la verdad: así deben verse los límites del mapa. Gracias por jugar.",
		"unlock": "mision:total:1000", "mision": "Derrota a 1000 enemigos"},
]

static var _heard: Dictionary = {}
static var _loaded := false
## Los tests del editor lo apagan para no tocar el guardado real.
static var persist := true
## Pistas desbloqueadas que todavía no se vieron en la galería (marca NUEVA); se guardan.
static var _fresh: Dictionary = {}
## Bajas por enemigo (id del códice) para las misiones de los bocetos; se guardan.
static var _kills: Dictionary = {}
## Bocetos de misión cuyo desbloqueo ya se avisó con el cartel (así no se repite); se guardan.
static var _notified: Dictionary = {}
## Otros contadores de misiones ("arma:hacha", "cofre:normal"…); se guardan.
static var _extra: Dictionary = {}

# --- Guardado ---

static func _ensure_loaded() -> void:
	if _loaded: return
	_loaded = true
	_heard.clear()
	_fresh.clear()
	_kills.clear()
	_notified.clear()
	_extra.clear()
	if not FileAccess.file_exists(SAVE_PATH): return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file: return
	var json = JSON.parse_string(file.get_as_text())
	if typeof(json) != TYPE_DICTIONARY: return
	var raw = json.get("tracks", [])
	if raw is Array:
		for id in raw:
			_heard[str(id)] = true
	var raw_kills = json.get("kills", {})
	if raw_kills is Dictionary:
		for id in raw_kills:
			_kills[str(id)] = int(raw_kills[id])
	var raw_extra = json.get("extra", {})
	if raw_extra is Dictionary:
		for id in raw_extra:
			_extra[str(id)] = int(raw_extra[id])
	var raw_notified = json.get("avisados", [])
	if raw_notified is Array:
		for id in raw_notified:
			_notified[str(id)] = true
	var raw_fresh = json.get("nuevas", [])
	if raw_fresh is Array:
		for id in raw_fresh:
			_fresh[str(id)] = true

static func _save() -> void:
	# la demo del evento no guarda progreso (igual que GameData.save_game)
	if not persist or GameData.event_demo_active: return
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"tracks": _heard.keys(), "nuevas": _fresh.keys(), "kills": _kills, "extra": _extra, "avisados": _notified.keys()}))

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
		"mision":
			var pr = mission_progress(s)
			return pr.x >= pr.y
	return true

# --- Misiones ---

static func kills_of(enemy_id: String) -> int:
	_ensure_loaded()
	return int(_kills.get(enemy_id, 0))

static func extra_of(key: String) -> int:
	_ensure_loaded()
	return int(_extra.get(key, 0))

## Suma 1 a un contador de misiones que no es de bajas por enemigo ("arma:hacha", "cofre:trap").
## Devuelve los bocetos que se desbloquearon con esto, como register_kill.
static func register_extra(key: String) -> Array:
	_ensure_loaded()
	_extra[key] = int(_extra.get(key, 0)) + 1
	var news := check_new_unlocks()
	if not news.is_empty() or int(_extra[key]) % 5 == 0:
		_save()
	return news

static func total_kills() -> int:
	_ensure_loaded()
	var n := 0
	for id in _kills:
		n += int(_kills[id])
	return n

## Avance de la misión de un boceto: x = lo que lleva, y = lo que pide. Si no es de misión, (0, 0).
static func mission_progress(s: Dictionary) -> Vector2i:
	var parts = str(s.get("unlock", "")).split(":")
	if parts[0] != "mision" or parts.size() < 3: return Vector2i.ZERO
	match parts[1]:
		"kills":
			return Vector2i(kills_of(parts[2]), int(parts[3])) if parts.size() > 3 else Vector2i.ZERO
		"total":
			return Vector2i(total_kills(), int(parts[2]))
		"muertes":
			return Vector2i(GameData.units_lost, int(parts[2]))
		"arma":
			return Vector2i(extra_of("arma:" + parts[2]), int(parts[3])) if parts.size() > 3 else Vector2i.ZERO
		"cofres":
			return Vector2i(extra_of("cofre:" + parts[2]), int(parts[3])) if parts.size() > 3 else Vector2i.ZERO
		"cofres_todos":
			return Vector2i(mini(extra_of("cofre:normal"), mini(extra_of("cofre:locked"), extra_of("cofre:trap"))), int(parts[2]))
		"sinergia":
			return Vector2i(1 if GameData.is_synergy_discovered(parts[2]) else 0, 1)
	return Vector2i.ZERO

## Cuenta una baja (id del códice del enemigo). Devuelve los ids de los bocetos de misión
## que con esta baja se desbloquearon, para avisar con el cartel.
static func register_kill(enemy_id: String) -> Array:
	_ensure_loaded()
	_kills[enemy_id] = int(_kills.get(enemy_id, 0)) + 1
	var news := check_new_unlocks()
	# se guarda cada pocas bajas y siempre que hay un desbloqueo, no en cada una
	if not news.is_empty() or total_kills() % 5 == 0:
		_save()
	return news

## Bocetos de misión que ya se cumplieron y todavía no se avisaron (también sirve tras morir).
static func check_new_unlocks() -> Array:
	_ensure_loaded()
	var news := []
	for s in SKETCHES:
		if _notified.has(s.id) or not _sketch_unlocked(s): continue
		_notified[s.id] = true
		if str(s.get("unlock", "")).begins_with("mision"):
			news.append(s.id)
	return news

static func sketch_info(id: String) -> Dictionary:
	for s in SKETCHES:
		if s.id == id:
			return s
	return {}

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

static func _locked_hint(s: Dictionary) -> String:
	var pr = mission_progress(s)
	if pr.y > 1 and s.has("mision"):
		return "Misión: %s  ·  %d / %d" % [s.mision, mini(pr.x, pr.y), pr.y]
	if pr.y == 1 and s.has("mision"):
		return "Misión: %s" % s.mision
	return "Sigue avanzando para desbloquear este boceto."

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
			"desc": s.get("desc", "") if unlocked else _locked_hint(s),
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
