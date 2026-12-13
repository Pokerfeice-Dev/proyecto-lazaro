extends Area2D

@export var speed: float = 500.0
@export var lifetime: float = 4.0

var direction: Vector2 = Vector2.RIGHT
var damage: float = 10.0
var target_group: String = "player"
var source_name: String = "Infección Lázaro"
var _boss_fx: Node2D
var _exploding := false
const EnemyNavigation = preload("res://Scripts/World/enemy_navigation.gd")

# Rebote y persecución opcionales: con los valores por defecto la bala vuela recto como siempre.
var bounces_left: int = 0
var homing_turn_rate: float = 0.0 # radianes por segundo
var homing_time_left: float = 0.0

@onready var anim_sprite = $AnimatedSprite2D

func setup(dir: Vector2, dmg: float, target: String, _is_crit: bool = false):
	direction = dir.normalized()
	damage = dmg
	target_group = target
	rotation = direction.angle()

func _ready():
	anim_sprite.play("shoot")
	ProjectileContrast.attach(self)
	get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _physics_process(delta):
	_steer_towards_target(delta)
	if bounces_left > 0 and _bounce_off_wall(delta): return
	global_position += direction * speed * delta

# Gira hacia el objetivo mientras dure la persecución (balas teledirigidas).
func _steer_towards_target(delta: float) -> void:
	if homing_turn_rate <= 0.0 or homing_time_left <= 0.0: return
	homing_time_left -= delta
	var targets = get_tree().get_nodes_in_group(target_group)
	if targets.is_empty(): return
	var wanted = direction.angle_to((targets[0].global_position - global_position).normalized())
	var turn = clampf(wanted, -homing_turn_rate * delta, homing_turn_rate * delta)
	direction = direction.rotated(turn)
	rotation = direction.angle()

# Mira un poco más allá del paso de este cuadro; si hay una pared, refleja la dirección.
func _bounce_off_wall(delta: float) -> bool:
	var reach = speed * delta + 6.0
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + direction * reach)
	query.collision_mask = EnemyNavigation.OBSTACLE_MASK
	var hit = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty(): return false
	direction = direction.bounce(hit.normal).normalized()
	rotation = direction.angle()
	global_position = hit.position + hit.normal * 2.0
	bounces_left -= 1
	return true

func enable_boss_comet(enhanced: bool = false) -> void:
	if is_instance_valid(_boss_fx): return
	_boss_fx = preload("res://Scripts/Effects/boss_projectile_fx.gd").new()
	_boss_fx.enhanced = enhanced
	_boss_fx.flight_speed = speed
	add_child(_boss_fx)
	anim_sprite.hide()

# --- Señales ---

func _on_body_entered(body: Node2D):
	if _exploding: return
	if body.is_in_group(target_group):
		if body.is_in_group("player") and body.has_method("_is_arrogancia_reflect_active") and body._is_arrogancia_reflect_active():
			if body.has_method("on_arrogancia_reflect"):
				body.on_arrogancia_reflect(global_position)
			_reflect_back()
			return
		if body.has_method("take_damage"):
			# la flecha apunta en contra de la dirección de vuelo del proyectil (de donde vino el disparo)
			var source_position = global_position - direction * 9999.0
			body.take_damage(int(damage), source_name, source_position)
		_explode()
	elif not body.is_in_group("enemy") and not body.is_in_group("projectile_pass"):
		# Si todavía le queda un rebote y el rayo no alcanzó a verla, vuelve por donde vino.
		if bounces_left > 0:
			bounces_left -= 1
			direction = -direction
			rotation = direction.angle()
			return
		# Colisión con pared u otro objeto sólido
		_explode()

# Sinergia Arrogancia (maza): en vez de pegarle al jugador, la bala se destruye
# y nace una bala "devuelta" (con dano reducido) viajando en direccion contraria
# hacia los enemigos. Reusa la escena base de proyectil del jugador para heredar
# su colision/dano contra enemigos ya probados.
func _reflect_back() -> void:
	call_deferred("_spawn_reflected_projectile")
	set_physics_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	var col = get_node_or_null("CollisionShape2D")
	if col:
		col.set_deferred("disabled", true)
	queue_free()

func _spawn_reflected_projectile() -> void:
	var reflected_scene = load("res://Scenes/Projectiles/Projectile.tscn")
	if reflected_scene and is_inside_tree() and get_tree() and get_tree().current_scene:
		var reflected = reflected_scene.instantiate()
		get_tree().current_scene.add_child(reflected)
		reflected.global_position = global_position
		reflected.setup(-direction, damage * 0.5, "enemy")
		reflected.modulate = Color(1.4, 1.1, 0.3)

func _explode():
	if _exploding: return
	_exploding = true
	set_physics_process(false)
	# Desactivamos monitoreo para no colisionar más de una vez
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	
	if is_instance_valid(_boss_fx):
		_boss_fx.impact()
	else:
		anim_sprite.show()
	anim_sprite.play("explosion")
	
	# Usamos un timer o la señal de la animación para borrarlo
	if not anim_sprite.animation_finished.is_connected(queue_free):
		anim_sprite.animation_finished.connect(queue_free)
