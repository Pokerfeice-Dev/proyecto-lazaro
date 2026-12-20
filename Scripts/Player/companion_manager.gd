extends Node
class_name CompanionManager

## Experimento "Compañeros" (Opciones > Experimentos). Si está activado, en cada sala de combate
## aparecen tres bichos geométricos que acompañan a Lázaro. Al apagarlo, o al cambiar de sala,
## desaparecen. Va como hijo del jugador (lo crea player._initialize_protocols).

const BUG_COUNT := 3
const BUG_SCRIPT := preload("res://Scripts/Player/companion_bug.gd")

var _bugs: Array[Node2D] = []
var _room_id := 0

func _process(_delta: float) -> void:
	var room := get_tree().current_scene
	var player := get_parent() as Node2D
	if room == null or player == null:
		return
	var wanted: bool = FxSettings.on("companeros") and room.is_in_group("combat_room")
	if room.get_instance_id() != _room_id:
		_room_id = room.get_instance_id()
		_clear()
	if not wanted:
		if not _bugs.is_empty():
			_clear()
		return
	if _bugs.is_empty():
		_spawn(room, player)

func _spawn(room: Node, player: Node2D) -> void:
	for i in BUG_COUNT:
		var bug: Node2D = BUG_SCRIPT.new()
		bug.set("kind", i)
		bug.set("slot_index", i)
		room.add_child(bug)
		bug.global_position = player.global_position + Vector2(randf_range(-30.0, 30.0), randf_range(-20.0, 20.0))
		_bugs.append(bug)

func _clear() -> void:
	for b in _bugs:
		if is_instance_valid(b):
			b.queue_free()
	_bugs.clear()
