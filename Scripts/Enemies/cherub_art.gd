extends Node2D

## Dibujo del Querubín (ojo con alas) hecho solo con formas: así no necesita sprites.
## Lee el estado del enemigo padre (tiempo, aviso de disparo, hacia dónde mira).

const BONE := Color("e9dcc0")
const BONE_DARK := Color("a8946a")
const GOLD := Color("ffc94a")
const VEIN := Color("b8323a")

func _ready() -> void:
	# sin iluminación: contra el vacío oscuro de la zona 3 tiene que leerse igual
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var host := get_parent()
	if host == null:
		return
	var t: float = host.get("art_time") if host.get("art_time") != null else 0.0
	var tele: float = host.get("telegraph_ratio") if host.get("telegraph_ratio") != null else 0.0
	var aim: Vector2 = host.get("aim_dir") if host.get("aim_dir") != null else Vector2.DOWN
	var bob := Vector2(0.0, -14.0 + sin(t * 3.0) * 3.0)
	_draw_wings(bob, t, tele)
	_draw_halo(bob, t)
	_draw_eye(bob, aim, tele)

func _draw_wings(c: Vector2, t: float, tele: float) -> void:
	# al apuntar abre las alas; si no, aletea
	var flap := sin(t * 8.0) * 0.28 * (1.0 - tele) + tele * 0.55
	for side in [-1.0, 1.0]:
		# par de arriba (grande) y par de abajo (chico), cada ala con plumas en abanico
		_draw_wing_pair(c, side, -0.55 - flap, 26.0, 5)
		_draw_wing_pair(c, side, 0.55 + flap * 0.6, 17.0, 4)

func _draw_wing_pair(c: Vector2, side: float, base_angle: float, length: float, feathers: int) -> void:
	for i in feathers:
		var k := float(i) / float(maxi(feathers - 1, 1))
		var ang := base_angle + (k - 0.5) * 0.7
		var dir := Vector2(side * cos(ang), sin(ang))
		var perp := Vector2(-dir.y, dir.x)
		var len := length * (1.0 - 0.18 * absf(k - 0.5) * 2.0)
		var root := c + Vector2(side * 7.0, 0.0)
		var tip := root + dir * len
		var pts := PackedVector2Array([root + perp * 2.4, tip, root - perp * 2.4])
		draw_colored_polygon(pts, BONE if i % 2 == 0 else BONE.darkened(0.08))
		draw_polyline(PackedVector2Array([root + perp * 2.4, tip, root - perp * 2.4]), BONE_DARK, 1.0)

func _draw_halo(c: Vector2, t: float) -> void:
	var pulse := 0.65 + 0.35 * sin(t * 4.0)
	var pts := PackedVector2Array()
	for i in 25:
		var a := float(i) / 24.0 * TAU
		pts.append(c + Vector2(0.0, -17.0) + Vector2(cos(a) * 9.0, sin(a) * 3.0))
	draw_polyline(pts, Color(GOLD.r, GOLD.g, GOLD.b, pulse), 1.8)

func _draw_eye(c: Vector2, aim: Vector2, tele: float) -> void:
	# globo ocular: esclerótica crema con venitas, iris dorado→rojo al cargar, pupila que sigue
	var sclera := PackedVector2Array()
	for i in 20:
		var a := float(i) / 20.0 * TAU
		sclera.append(c + Vector2(cos(a) * 10.5, sin(a) * 9.0))
	draw_colored_polygon(sclera, Color("f4ecd8"))
	draw_polyline(sclera + PackedVector2Array([sclera[0]]), VEIN.darkened(0.3), 1.5)
	draw_line(c + Vector2(-9, -2), c + Vector2(-5, -1), VEIN, 1.0)
	draw_line(c + Vector2(9, 3), c + Vector2(5, 2), VEIN, 1.0)
	draw_line(c + Vector2(7, -5), c + Vector2(4, -3), VEIN, 1.0)
	var look := aim.normalized() * 3.2
	var iris_col := GOLD.lerp(Color("ff3b2f"), tele)
	draw_circle(c + look, 6.0 + tele * 1.2, iris_col)
	draw_circle(c + look, 6.0 + tele * 1.2, Color(0.35, 0.1, 0.05), false, 1.0)
	draw_rect(Rect2(c + look - Vector2(1.0, 4.0), Vector2(2.0, 8.0)), Color(0.05, 0.02, 0.02))
	draw_circle(c + look + Vector2(-2.0, -2.0), 1.1, Color(1, 1, 1, 0.9))
	if tele > 0.0:
		# líneas de aviso del abanico de disparos
		for off in [-0.28, 0.0, 0.28]:
			var d := aim.normalized().rotated(off)
			draw_line(c + look + d * 10.0, c + look + d * (40.0 + 90.0 * tele), Color(1.0, 0.25, 0.2, 0.55 * tele), 1.2)
