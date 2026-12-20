extends EnemyBase

## Querubín (zona 3): ojo alado que vuela. Ignora los vacíos del suelo (solo lo frenan las paredes),
## orbita a Lázaro a media distancia y, tras un aviso de medio segundo, escupe un abanico de tres
## balas. Para esquivarlo: muévete en cuanto abra las alas o cruza el abanico con el dash.

const PROJECTILE := preload("res://Scenes/Enemies/enemy_shooter_projectile.tscn")

@export_category("Querubín")
@export var preferred_distance: float = 230.0
@export var fire_interval: float = 2.6
@export var telegraph_time: float = 0.6
@export var bullet_speed: float = 250.0
@export var bullet_count: int = 3
@export var spread_deg: float = 16.0

var art_time: float = 0.0
var telegraph_ratio: float = 0.0 # 0..1, lo usa el dibujo para abrir las alas y mostrar las líneas
var aim_dir: Vector2 = Vector2.DOWN

var _telegraph_left: float = 0.0
var _fire_cd: float = 1.4
var _orbit_dir: float = 1.0
var _orbit_timer: float = 3.0

func _ready() -> void:
	super._ready()
	set_collision_mask_value(5, false) # vuela: no le afectan los vacíos de la zona 3
	has_footstep_fx = false
	detection_radius = 1400.0
	_orbit_dir = 1.0 if randf() < 0.5 else -1.0
	_fire_cd = randf_range(1.0, 2.0)

func _get_enemy_shadow_dimensions() -> Dictionary:
	# la sombra queda en el piso, bien debajo del cuerpo flotante
	return {"size": Vector2(22.0, 9.0), "offset": Vector2(0.0, 24.0)}

func _apply_character_look() -> void:
	pass # dibujado con formas, sin volumen ni sombra proyectada

func _unlock_bestiary_entry() -> void:
	pass # todavía no tiene entrada en el bestiario

func process_movement(delta: float) -> void:
	if is_dying or not is_instance_valid(target):
		velocity = Vector2.ZERO
		return
	art_time += delta
	var to_p: Vector2 = target.global_position - global_position
	var dist := to_p.length()
	if dist > 1.0:
		aim_dir = to_p / dist
	_orbit_timer -= delta
	if _orbit_timer <= 0.0:
		_orbit_dir = -_orbit_dir
		_orbit_timer = randf_range(2.5, 4.5)
	if _telegraph_left > 0.0:
		_telegraph_left -= delta
		telegraph_ratio = clampf(1.0 - _telegraph_left / telegraph_time, 0.0, 1.0)
		velocity = velocity.lerp(Vector2.ZERO, minf(1.0, 6.0 * delta))
		if _telegraph_left <= 0.0:
			telegraph_ratio = 0.0
			_fire()
		return
	var radial := clampf((dist - preferred_distance) / 80.0, -1.0, 1.0)
	var tangent := aim_dir.orthogonal() * _orbit_dir
	var desired := (aim_dir * radial + tangent * 0.8).limit_length(1.0) * move_speed
	velocity = velocity.lerp(desired, minf(1.0, 4.0 * delta))
	_fire_cd -= delta
	if _fire_cd <= 0.0 and dist < 540.0:
		_telegraph_left = telegraph_time
		_fire_cd = fire_interval

func _fire() -> void:
	if is_dying or not is_instance_valid(target):
		return
	var base := lead_direction(global_position, bullet_speed, 0.6)
	var half := float(bullet_count - 1) * 0.5
	for i in bullet_count:
		var ang := deg_to_rad((float(i) - half) * spread_deg)
		var proj = PROJECTILE.instantiate()
		register_attack(proj)
		proj.source_name = "Querubín"
		get_tree().current_scene.add_child(proj)
		proj.global_position = global_position + Vector2(0.0, -14.0)
		proj.setup(base.rotated(ang), damage, "player")
		proj.speed = bullet_speed

func die() -> void:
	telegraph_ratio = 0.0
	_telegraph_left = 0.0
	super.die()

# Muerte: las plumas salen despedidas y se desvanecen.
func _spawn_pixel_death() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	for i in 12:
		var f := Polygon2D.new()
		f.polygon = PackedVector2Array([Vector2(0, 0), Vector2(7, -2), Vector2(0, 2)])
		f.color = Color("e9dcc0") if i % 3 != 0 else Color("ffc94a")
		f.z_index = 6
		scene.add_child(f)
		f.global_position = global_position + Vector2(0.0, -14.0)
		var ang := randf() * TAU
		f.rotation = ang
		var tw := f.create_tween().set_parallel(true)
		tw.tween_property(f, "global_position", f.global_position + Vector2(cos(ang), sin(ang)) * randf_range(24.0, 60.0) + Vector2(0.0, 14.0), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(f, "modulate:a", 0.0, 0.7)
		tw.chain().tween_callback(f.queue_free)
