class_name ProjectileContrast
extends Node2D

## Aro claro con borde oscuro alrededor de los proyectiles enemigos (opción de
## accesibilidad "Contraste de proyectiles"): se distinguen mejor del fondo y de
## los efectos. Uso: ProjectileContrast.attach(proyectil) en su _ready.

const DEFAULT_RADIUS := 14.0

var radius := DEFAULT_RADIUS

static func attach(projectile: Node2D, halo_radius: float = DEFAULT_RADIUS) -> void:
	if not FxSettings.on("proyectiles_contraste"): return
	var halo = ProjectileContrast.new()
	halo.radius = halo_radius
	halo.show_behind_parent = true # detras del dibujo de la bala, pero sobre el piso
	projectile.add_child(halo)

func _draw() -> void:
	draw_arc(Vector2.ZERO, radius + 1.5, 0.0, TAU, 28, Color(0.0, 0.0, 0.0, 0.75), 3.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 28, Color(1.0, 0.95, 0.75, 0.95), 2.0)
