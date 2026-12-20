extends Node2D
class_name AuxGun

## Protocolo "Arma Auxiliar" (dic 2026): un cañón flotante que orbita a Lázaro y dispara
## solo al enemigo más cercano. Hace el 40% del daño del arma principal (mínimo 4).
## No ocupa ningún slot: es un tercer arma "de apoyo" que solo existe mientras el protocolo
## está equipado y la sala es de combate.

const FIRE_INTERVAL := 0.9
const RANGE := 420.0
const DAMAGE_RATIO := 0.4
const MIN_DAMAGE := 4.0
const PROJECTILE := preload("res://Scenes/Projectiles/Projectile.tscn")
const COLOR_BODY := Color("c8ced6")
const COLOR_GLOW := Color("ff7a3c")

var target_player: Node2D = null
var _cooldown := 0.6
var _t := 0.0
var _aim := Vector2.RIGHT
var _recoil := 0.0

func _ready() -> void:
	add_to_group("aux_gun")
	z_index = 3
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target_player):
		var players := get_tree().get_nodes_in_group("player")
		if players.is_empty():
			return
		target_player = players[0]
	if GameData.active_protocol != "arma_auxiliar":
		queue_free()
		return
	_t += delta
	_recoil = maxf(0.0, _recoil - delta * 6.0)
	var home := target_player.global_position + Vector2(cos(_t * 1.6) * 46.0, -34.0 + sin(_t * 2.4) * 6.0)
	global_position = global_position.lerp(home, minf(1.0, 7.0 * delta))
	var enemy := _nearest_enemy()
	if enemy != null:
		_aim = _aim.lerp(global_position.direction_to(enemy.global_position), minf(1.0, 12.0 * delta)).normalized()
	_cooldown -= delta
	if _cooldown <= 0.0 and enemy != null and target_player.get("is_cutscene_frozen") != true:
		_fire(enemy)
	queue_redraw()

func _nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_d := RANGE
	for e in get_tree().get_nodes_in_group("enemy"):
		if not ProtocolRuntime.valid_enemy(e):
			continue
		var d := global_position.distance_to(e.global_position)
		if d < best_d:
			best_d = d
			best = e
	return best

func _fire(enemy: Node2D) -> void:
	_cooldown = FIRE_INTERVAL
	_recoil = 1.0
	var dmg := MIN_DAMAGE
	if target_player.has_method("_get_weapon_damage"):
		dmg = maxf(MIN_DAMAGE, float(target_player._get_weapon_damage()) * DAMAGE_RATIO)
	var proj = PROJECTILE.instantiate()
	proj.set_meta("protocol_metric", "aux_damage")
	proj.set_meta("protocol_bonus_ratio", 1.0)
	get_tree().current_scene.add_child(proj)
	proj.global_position = global_position + _aim * 12.0
	proj.setup(global_position.direction_to(enemy.global_position), dmg, "enemy", false)

func _draw() -> void:
	# cañón chico: cuerpo cuadrado + caño que apunta al objetivo
	var back := -_aim * _recoil * 3.0
	draw_rect(Rect2(back - Vector2(5, 5), Vector2(10, 10)), COLOR_BODY)
	draw_rect(Rect2(back - Vector2(5, 5), Vector2(10, 10)), Color(0.1, 0.12, 0.15), false, 1.0)
	draw_line(back + _aim * 3.0, back + _aim * 14.0, COLOR_BODY, 4.0)
	draw_circle(back + _aim * 14.0, 2.0, COLOR_GLOW)
