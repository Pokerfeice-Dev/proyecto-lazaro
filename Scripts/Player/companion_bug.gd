extends Node2D
class_name CompanionBug

## Compañero del experimento "Compañeros" (dic 2026). Es un bichito hecho solo con formas
## geométricas (escarabajo, polilla o araña). Sigue a Lázaro en una posición propia y, si hay un
## enemigo cerca, se lanza a morderlo y vuelve. No bloquea ni recibe daño: es un aliado de apoyo.

enum Kind { ESCARABAJO, POLILLA, ARANA }

const BITE_DAMAGE := 3
const BITE_INTERVAL := 0.7
const HUNT_RANGE := 170.0
const BITE_REACH := 14.0
const FOLLOW_SPEED := 9.0
const HUNT_SPEED := 260.0

var kind: int = Kind.ESCARABAJO
var slot_index := 0
var target_player: Node2D = null

var _t := 0.0
var _bite_cd := 0.0
var _heading := Vector2.RIGHT
var _hunting := false
var _bite_flash := 0.0

func _ready() -> void:
	add_to_group("companion_bug")
	z_index = 2
	_t = randf() * 10.0
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target_player):
		var players := get_tree().get_nodes_in_group("player")
		if players.is_empty():
			return
		target_player = players[0]
	_t += delta
	_bite_cd = maxf(0.0, _bite_cd - delta)
	_bite_flash = maxf(0.0, _bite_flash - delta * 5.0)
	var enemy := _nearest_enemy()
	_hunting = enemy != null and _bite_cd <= 0.0
	if _hunting:
		_chase(enemy, delta)
	else:
		_follow(delta)
	queue_redraw()

func _slot_position() -> Vector2:
	# cada bicho orbita a Lázaro con su propio desfase para que no se amontonen
	var ang := _t * 0.9 + float(slot_index) * TAU / 3.0
	return target_player.global_position + Vector2(cos(ang) * 52.0, sin(ang) * 30.0 + 6.0)

func _follow(delta: float) -> void:
	var goal := _slot_position()
	var to_goal := goal - global_position
	if to_goal.length() > 4.0:
		_heading = _heading.lerp(to_goal.normalized(), minf(1.0, 10.0 * delta)).normalized()
	global_position = global_position.lerp(goal, minf(1.0, FOLLOW_SPEED * delta))

func _chase(enemy: Node2D, delta: float) -> void:
	var to_enemy := enemy.global_position - global_position
	_heading = to_enemy.normalized() if to_enemy.length() > 1.0 else _heading
	if to_enemy.length() <= BITE_REACH:
		_bite(enemy)
		return
	global_position += _heading * minf(HUNT_SPEED * delta, to_enemy.length())

func _bite(enemy: Node2D) -> void:
	_bite_cd = BITE_INTERVAL
	_bite_flash = 1.0
	if enemy.has_method("take_damage"):
		enemy.take_damage(BITE_DAMAGE, false)

func _nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_d := HUNT_RANGE
	for e in get_tree().get_nodes_in_group("enemy"):
		if not ProtocolRuntime.valid_enemy(e):
			continue
		var d := global_position.distance_to(e.global_position)
		if d < best_d:
			best_d = d
			best = e
	return best

# ---------- dibujo con formas geométricas ----------

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, _heading.angle(), Vector2.ONE)
	match kind:
		Kind.POLILLA:
			_draw_moth()
		Kind.ARANA:
			_draw_spider()
		_:
			_draw_beetle()

func _draw_beetle() -> void:
	var shell := Color("3fd6b4")
	var dark := Color("0e3b36")
	var step := sin(_t * 22.0) * 2.0
	for i in 3:
		var x := -4.0 + float(i) * 4.0
		var s := step if i % 2 == 0 else -step
		draw_line(Vector2(x, -4), Vector2(x + s, -9), dark, 1.5)
		draw_line(Vector2(x, 4), Vector2(x - s, 9), dark, 1.5)
	draw_colored_polygon(_ellipse(Vector2.ZERO, 8.0, 5.5), shell)
	draw_line(Vector2(-7, 0), Vector2(7, 0), dark, 1.2)
	draw_circle(Vector2(9, 0), 3.4, dark)
	draw_line(Vector2(11, -1), Vector2(15, -4), dark, 1.0)
	draw_line(Vector2(11, 1), Vector2(15, 4), dark, 1.0)
	if _bite_flash > 0.0:
		draw_circle(Vector2(12, 0), 3.0 + _bite_flash * 3.0, Color(1, 1, 1, _bite_flash))

func _draw_moth() -> void:
	var wing := Color("b48cff")
	var body := Color("4b2f7a")
	var flap := 0.35 + 0.65 * absf(sin(_t * 18.0))
	var up := PackedVector2Array([Vector2(1, 0), Vector2(-9, -12.0 * flap), Vector2(-11, -2)])
	var down := PackedVector2Array([Vector2(1, 0), Vector2(-9, 12.0 * flap), Vector2(-11, 2)])
	draw_colored_polygon(up, wing)
	draw_colored_polygon(down, wing)
	draw_colored_polygon(_ellipse(Vector2.ZERO, 6.0, 2.6), body)
	draw_circle(Vector2(6, 0), 2.4, body)
	draw_line(Vector2(7, -1), Vector2(12, -5), body, 1.0)
	draw_line(Vector2(7, 1), Vector2(12, 5), body, 1.0)
	if _bite_flash > 0.0:
		draw_circle(Vector2(9, 0), 3.0 + _bite_flash * 3.0, Color(1, 1, 1, _bite_flash))

func _draw_spider() -> void:
	var body := Color("ff8a4c")
	var dark := Color("4a1d0a")
	var w := sin(_t * 20.0) * 1.8
	for i in 4:
		var x := -3.0 + float(i) * 2.6
		var s := w if i % 2 == 0 else -w
		draw_polyline(PackedVector2Array([Vector2(x, -2), Vector2(x + s, -8), Vector2(x + 4.0 + s, -11)]), dark, 1.3)
		draw_polyline(PackedVector2Array([Vector2(x, 2), Vector2(x - s, 8), Vector2(x + 4.0 - s, 11)]), dark, 1.3)
	draw_circle(Vector2(-3, 0), 5.2, body)
	draw_circle(Vector2(3.5, 0), 3.4, body)
	draw_circle(Vector2(5, -1.2), 0.9, dark)
	draw_circle(Vector2(5, 1.2), 0.9, dark)
	if _bite_flash > 0.0:
		draw_circle(Vector2(8, 0), 3.0 + _bite_flash * 3.0, Color(1, 1, 1, _bite_flash))

func _ellipse(center: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 16:
		var a := float(i) / 16.0 * TAU
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts
