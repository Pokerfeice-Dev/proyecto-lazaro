extends RefCounted
class_name KeyBindings

## Teclas del teclado que el jugador puede cambiar (pestaña "Controles" de Opciones).
## Solo se cambian movimiento, dash e inventario: interactuar (E) y pausa (Esc) quedan
## fijos porque muchos carteles del juego los nombran. Lo elegido se guarda en
## user://controles.cfg y se aplica al InputMap al arrancar (ver InputMode._bind_gamepad).
## El joystick no se toca: sus botones son siempre los mismos.

const PATH := "user://controles.cfg"
const SECTION := "teclas"

## defecto: teclas con las que arranca la acción (la primera es la "principal").
## etiquetas: nombres con que los carteles del juego llaman a esas teclas por defecto.
const ACTIONS := [
	{"action": "move_up", "texto": "Mover arriba", "defecto": [KEY_W], "etiquetas": ["W"], "desc": "Mueve a Lázaro hacia arriba."},
	{"action": "move_down", "texto": "Mover abajo", "defecto": [KEY_S], "etiquetas": ["S"], "desc": "Mueve a Lázaro hacia abajo."},
	{"action": "move_left", "texto": "Mover a la izquierda", "defecto": [KEY_A], "etiquetas": ["A"], "desc": "Mueve a Lázaro hacia la izquierda."},
	{"action": "move_right", "texto": "Mover a la derecha", "defecto": [KEY_D], "etiquetas": ["D"], "desc": "Mueve a Lázaro hacia la derecha."},
	{"action": "dash", "texto": "Esquivar (dash)", "defecto": [KEY_SPACE, KEY_SHIFT], "etiquetas": ["ESPACIO", "SHIFT"], "desc": "Esquiva hacia donde te mueves. Por defecto son Espacio y Shift; al cambiarla queda solo la tecla que elijas."},
	{"action": "toggle_inventory", "texto": "Abrir inventario", "defecto": [KEY_I, KEY_TAB], "etiquetas": ["I", "TAB"], "desc": "Abre y cierra el inventario. Por defecto son I y Tab; al cambiarla queda solo la tecla que elijas."},
]

## Teclas que no se pueden asignar: las usan menús y atajos que no pasan por el InputMap.
const RESERVED := [KEY_ESCAPE, KEY_E, KEY_ENTER, KEY_KP_ENTER, KEY_U, KEY_T,
		KEY_F1, KEY_F2, KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10, KEY_F11, KEY_F12]

const KEY_NAMES := {
	KEY_ESCAPE: "ESC", KEY_SPACE: "ESPACIO", KEY_SHIFT: "SHIFT", KEY_TAB: "TAB", KEY_CTRL: "CTRL", KEY_ALT: "ALT",
	KEY_BACKSPACE: "RETROCESO", KEY_UP: "ARRIBA", KEY_DOWN: "ABAJO", KEY_LEFT: "IZQUIERDA",
	KEY_RIGHT: "DERECHA", KEY_CAPSLOCK: "BLOQ MAYUS", KEY_DELETE: "SUPR", KEY_INSERT: "INSERT",
	KEY_HOME: "INICIO", KEY_END: "FIN", KEY_PAGEUP: "RE PAG", KEY_PAGEDOWN: "AV PAG",
}

# acción -> tecla física elegida (solo las que se cambiaron)
static var _custom: Dictionary = {}
static var _loaded := false

static func definition(action: String) -> Dictionary:
	for d in ACTIONS:
		if d.action == action: return d
	return {}

static func _ensure_loaded() -> void:
	if _loaded: return
	_loaded = true
	_custom.clear()
	var cfg = ConfigFile.new()
	if cfg.load(PATH) != OK: return
	for d in ACTIONS:
		if cfg.has_section_key(SECTION, d.action):
			var code = int(cfg.get_value(SECTION, d.action))
			if code > 0 and not code in RESERVED:
				_custom[d.action] = code

static func _save() -> void:
	var cfg = ConfigFile.new()
	for action in _custom:
		cfg.set_value(SECTION, action, int(_custom[action]))
	cfg.save(PATH)

## Aplica al InputMap lo guardado (se llama una vez, al armar los botones del joystick).
static func apply_saved() -> void:
	_ensure_loaded()
	for action in _custom:
		_set_action_keys(action, [_custom[action]])

static func _set_action_keys(action: String, keys: Array) -> void:
	if not InputMap.has_action(action): return
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			InputMap.action_erase_event(action, ev)
	for k in keys:
		var ev = InputEventKey.new()
		ev.physical_keycode = k
		ev.device = -1
		InputMap.action_add_event(action, ev)

## Tecla física con la que se usa hoy la acción (la principal).
static func current_key(action: String) -> int:
	_ensure_loaded()
	if _custom.has(action):
		return _custom[action]
	var d = definition(action)
	return d.defecto[0] if not d.is_empty() else 0

static func is_custom(action: String) -> bool:
	_ensure_loaded()
	return _custom.has(action)

static func has_custom() -> bool:
	_ensure_loaded()
	return not _custom.is_empty()

## Cambia la tecla de una acción. Devuelve "" si salió bien o el motivo del rechazo.
## Si la tecla ya la usa otra acción de las que se pueden cambiar, intercambian teclas.
static func set_key(action: String, keycode: int) -> String:
	_ensure_loaded()
	if definition(action).is_empty():
		return "Esa acción no se puede cambiar."
	if keycode in RESERVED:
		return "%s está reservada por el juego." % key_text(keycode)
	var old = current_key(action)
	if keycode == old:
		return ""
	for d in ACTIONS:
		if d.action == action: continue
		if current_key(d.action) == keycode:
			_assign(d.action, old)  # intercambio
			break
		elif not _custom.has(d.action) and keycode in d.defecto:
			# era la tecla secundaria de otra acción (Shift del dash, Tab del inventario)
			_assign(d.action, current_key(d.action))
	# una tecla suelta que usen otras acciones del juego (fuera de las que se cambian)
	for other in InputMap.get_actions():
		var act_name = String(other)
		if act_name.begins_with("ui_") or act_name == action or not definition(act_name).is_empty():
			continue
		for ev in InputMap.action_get_events(other):
			if ev is InputEventKey and ev.physical_keycode == keycode:
				return "%s ya la usa otra acción del juego." % key_text(keycode)
	_assign(action, keycode)
	_save()
	return ""

static func _assign(action: String, keycode: int) -> void:
	var d = definition(action)
	if not d.is_empty() and keycode == d.defecto[0] and d.defecto.size() == 1:
		_custom.erase(action)
		_set_action_keys(action, d.defecto)
	else:
		_custom[action] = keycode
		_set_action_keys(action, [keycode])
	_save()

static func reset_all() -> void:
	_ensure_loaded()
	_custom.clear()
	for d in ACTIONS:
		_set_action_keys(d.action, d.defecto)
	_save()

## Nombre legible de una tecla física: "W", "ESPACIO", "SHIFT"...
static func key_text(physical: int) -> String:
	if KEY_NAMES.has(physical):
		return KEY_NAMES[physical]
	var code = DisplayServer.keyboard_get_keycode_from_physical(physical as Key)
	var s = OS.get_keycode_string(code if code != 0 else physical)
	return s.to_upper() if s != "" else "?"

## Lo que muestran los carteles: recibe el nombre de la tecla por defecto ("W", "ESPACIO"...)
## y devuelve el de la tecla elegida. Si no se cambió nada devuelve lo mismo.
static func display_label(default_label: String) -> String:
	_ensure_loaded()
	if _custom.is_empty():
		return default_label
	for d in ACTIONS:
		if _custom.has(d.action) and default_label in d.etiquetas:
			return key_text(_custom[d.action])
	return default_label
