extends Control
class_name OmniaShowcase

## Animación explicativa de una mejora o protocolo de O.M.N.I.A.
##  - stage(entry, tamaño): escenario grande para el detalle. Lázaro (su idle del
##    códice) demuestra qué hace la mejora: vida que sube, correr más rápido,
##    balas más fuertes, chatarra que vuela hacia él, etc.
##  - thumbnail(entry, lado): versión chica para las filas de la lista: Lázaro
##    con un brillo del color de la mejora y el ícono como insignia.
## Todo se dibuja por código (sin sprites extra): cada demo es una función
## _demo_<clave> que depende solo del tiempo.

const COIN := preload("res://Art/Scrap/Scrap_icon.png")
const LAZARO_BOX := 150.0
const BG := Color("#08141A")
const BG_LINE := Color("#12303A")
const RED := Color("#F25C54")
const GOLD := Color("#F4C45E")
const ACCENTS := {
	"integridad_estructural": Color("#6EE08A"),
	"servomotores": Color("#52D8E8"),
	"blindaje_compuesto": Color("#7FA8FF"),
	"sistema_ataque": Color("#FF7A59"),
	"sinapsis_acelerada": Color("#F4C45E"),
	"balistica_predictiva": Color("#E86BD2"),
	"compactador": Color("#F2B544"),
	"biomasa_eficiente": Color("#E86B7F"),
	"imanes_industriales": Color("#52A8FF"),
	"recuperacion_restos": Color("#7FE0A8"),
	"escaner_objetivos": Color("#B07CFF"),
	"circuito_emergencia": Color("#7FA8FF"),
	"reparacion_autonoma": Color("#6EE08A"),
	"nucleo_vampirico": Color("#E8506A"),
	"sobrecarga": Color("#FF9A3C"),
	"reflejo_sintetico": Color("#52D8E8"),
	"enjambre_residual": Color("#F4C45E"),
	"blindaje_reactivo": Color("#7FA8FF"),
	"furia_de_titanio": Color("#FF6A3C"),
	"reciclaje_instantaneo": Color("#F2B544"),
	"arma_auxiliar": Color("#FF7A3C"),
	"impulso_cinetico": Color("#E8C25A"),
	"cosecha_macabra": Color("#D8566A"),
}

var _key: String = ""
var _icon: Texture2D
var _accent: Color = Color.WHITE
var _compact: bool = false
var _with_lazaro: bool = true
var _t: float = 0.0
var _lazaro: CodexAnim
var _lazaro_x: float = 0.0
var _lazaro_flip: bool = false

static func accent_for(key: String) -> Color:
	return ACCENTS.get(key, UIStyle.COLOR_TEAL)

static func stage(entry: Dictionary, stage_size: Vector2) -> OmniaShowcase:
	var s = OmniaShowcase.new()
	s._setup(entry, stage_size, false)
	return s

static func thumbnail(entry: Dictionary, side: float) -> OmniaShowcase:
	var s = OmniaShowcase.new()
	s._setup(entry, Vector2(side, side), true)
	return s

func _setup(entry: Dictionary, box: Vector2, compact: bool) -> void:
	_key = str(entry.get("id", ""))
	_icon = entry.get("icon", null)
	_accent = accent_for(_key)
	_compact = compact
	# Lázaro aparece en las mejoras del cuerpo y de recursos; los protocolos lo usan en el escenario grande
	_with_lazaro = entry.get("kind", "") == "upgrade" or not compact
	custom_minimum_size = box
	size = box
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_t = randf() * 3.0
	if _with_lazaro:
		var art = 50.0 if compact else LAZARO_BOX
		_lazaro = CodexAnim.create("npcs", "lazaro", art, true, 1 if compact else PixelIcon.HERO)
		_lazaro.size = Vector2(art, art)
		_lazaro.pivot_offset = _lazaro.size / 2.0
		add_child(_lazaro)

func _process(delta: float) -> void:
	_t += delta
	if _with_lazaro and is_instance_valid(_lazaro):
		_place_lazaro()
	queue_redraw()

# Lázaro parado sobre el piso del escenario; las demos pueden moverlo.
func _place_lazaro() -> void:
	var box = _lazaro.size
	var cx = _lazaro_x if _lazaro_x != 0.0 else size.x * (0.5 if _compact else 0.3)
	var feet = size.y * (0.78 if not _compact else 0.86)
	_lazaro.position = Vector2(cx - box.x / 2.0, feet - box.y * 0.5 - box.y * (0.36 if _compact else 0.47))
	_lazaro.scale.x = -1.0 if _lazaro_flip else 1.0

# --- Utilidades de dibujo ---

func _ground() -> float:
	return size.y * 0.78

func _hero_x() -> float:
	return size.x * 0.30

func _enemy_x() -> float:
	return size.x * 0.80

func _loop(period: float, offset: float = 0.0) -> float:
	return fposmod((_t + offset) / period, 1.0)

func _ease(x: float) -> float:
	var v = clampf(x, 0.0, 1.0)
	return v * v * (3.0 - 2.0 * v)

func _span(p: float, a: float, b: float) -> float:
	return clampf((p - a) / maxf(0.0001, b - a), 0.0, 1.0)

func _text(at: Vector2, s: String, font_size: int, color: Color) -> void:
	var f = get_theme_default_font()
	var w = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var p = at - Vector2(w / 2.0, 0.0)
	draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, Color(0, 0, 0, color.a * 0.85))
	draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)

func _bar(r: Rect2, ratio: float, color: Color) -> void:
	draw_rect(r, Color(0, 0, 0, 0.7))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(ratio, 0.0, 1.0), r.size.y)), color)
	draw_rect(r, Color(1, 1, 1, 0.35), false, 1.0)

func _enemy(at: Vector2, scale_f: float, color: Color, flash: float = 0.0) -> void:
	var c = color.lerp(Color.WHITE, flash)
	draw_circle(at, 22.0 * scale_f, c)
	draw_circle(at + Vector2(-8, -4) * scale_f, 5.0 * scale_f, Color.BLACK)
	draw_circle(at + Vector2(6, -4) * scale_f, 5.0 * scale_f, Color.BLACK)
	draw_circle(at + Vector2(-8, -4) * scale_f, 2.0 * scale_f, Color(1, 0.3, 0.3))
	draw_circle(at + Vector2(6, -4) * scale_f, 2.0 * scale_f, Color(1, 0.3, 0.3))

func _bullet(at: Vector2, color: Color, radius: float = 4.0) -> void:
	draw_line(at - Vector2(radius * 3.0, 0), at, Color(color, 0.35), radius * 1.2)
	draw_circle(at, radius, color)
	draw_circle(at, radius * 0.5, Color.WHITE)

func _heart(at: Vector2, r: float, color: Color) -> void:
	draw_circle(at + Vector2(-r * 0.5, 0), r * 0.55, color)
	draw_circle(at + Vector2(r * 0.5, 0), r * 0.55, color)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-r * 1.0, r * 0.2), at + Vector2(r * 1.0, r * 0.2), at + Vector2(0, r * 1.25)]), color)

func _coin(at: Vector2, px: float, alpha: float = 1.0) -> void:
	draw_texture_rect(COIN, Rect2(at - Vector2(px, px) / 2.0, Vector2(px, px)), false, Color(1, 1, 1, alpha))

func _meat(at: Vector2, r: float, alpha: float = 1.0) -> void:
	draw_circle(at, r, Color(0.86, 0.26, 0.34, alpha))
	draw_circle(at + Vector2(-r * 0.3, -r * 0.3), r * 0.4, Color(1.0, 0.55, 0.6, alpha))

func _hero_center() -> Vector2:
	var cx = _lazaro_x if _lazaro_x != 0.0 else _hero_x()
	return Vector2(cx, _ground() - 48.0)

# --- Fondo y selector de demo ---

func _draw() -> void:
	var w = size.x
	var h = size.y
	draw_rect(Rect2(Vector2.ZERO, size), BG)
	var pulse = 0.5 + 0.5 * sin(_t * 2.0)
	var center = Vector2(w * 0.5 if _compact else (_lazaro_x if _lazaro_x != 0.0 else _hero_x()), h * 0.55)
	for i in 4:
		draw_circle(center, (h * 0.5) * (1.0 - i * 0.2), Color(_accent, (0.06 + 0.03 * pulse) * (i + 1) * 0.6))
	if _compact:
		_draw_thumbnail()
		return
	# cuadrícula tenue y piso
	var step = 28.0
	var gx = fposmod(-_t * 6.0, step)
	while gx < w:
		draw_line(Vector2(gx, 0), Vector2(gx, h), BG_LINE, 1.0)
		gx += step
	for gy in range(0, int(h), int(step)):
		draw_line(Vector2(0, gy), Vector2(w, gy), BG_LINE, 1.0)
	draw_line(Vector2(0, _ground() + 2.0), Vector2(w, _ground() + 2.0), Color(_accent, 0.6), 2.0)
	draw_rect(Rect2(0, _ground() + 4.0, w, h), Color(0, 0, 0, 0.35))
	var fn = "_demo_" + _key
	if has_method(fn):
		call(fn)
	draw_rect(Rect2(Vector2.ZERO, size), Color(_accent, 0.55), false, 2.0)

# Miniatura de la lista: insignia con el ícono y un destello que respira.
func _draw_thumbnail() -> void:
	var w = size.x
	var h = size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(_accent, 0.07))
	draw_rect(Rect2(Vector2.ZERO, size), Color(_accent, 0.5), false, 2.0)
	if not _with_lazaro:
		var s = minf(w, h) * 0.55
		if _icon:
			draw_texture_rect(_icon, Rect2(Vector2(w, h) / 2.0 - Vector2(s, s) / 2.0, Vector2(s, s)), false, _accent)
		return
	draw_line(Vector2(w * 0.15, h * 0.88), Vector2(w * 0.85, h * 0.88), Color(_accent, 0.6), 2.0)
	if _icon:
		var b = w * 0.34
		var at = Vector2(w - b - 3.0, 3.0)
		draw_rect(Rect2(at - Vector2(2, 2), Vector2(b + 4, b + 4)), Color(0, 0, 0, 0.75))
		draw_texture_rect(_icon, Rect2(at, Vector2(b, b)), false, _accent)

# =========================== ESTRUCTURA ===========================

func _demo_integridad_estructural() -> void:
	var p = _loop(2.6)
	var hc = _hero_center()
	var ratio = lerpf(0.55, 0.86, _ease(_span(p, 0.1, 0.5)))
	var r = Rect2(hc.x - 70, _ground() - 150, 140, 14)
	_bar(r, 0.55, _accent.darkened(0.2))
	_bar(r, ratio, _accent)
	draw_rect(Rect2(r.position + Vector2(r.size.x * 0.55, 0), Vector2(r.size.x * (ratio - 0.55), r.size.y)), Color(1, 1, 1, 0.6 * (1.0 - _span(p, 0.5, 0.9))))
	_heart(r.position + Vector2(-16, 7), 8.0, RED)
	_text(r.position + Vector2(r.size.x + 52, 14), "+2 HP", 22, Color(_accent, 1.0 - _span(p, 0.35, 0.95)))
	_text(Vector2(size.x * 0.5, 24), "VIDA MÁXIMA", 18, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 52), "▲", 24, Color(_accent, 0.5 + 0.5 * sin(_t * 5.0)))

func _demo_servomotores() -> void:
	var ph = _t * 1.5
	_lazaro_x = size.x * 0.5 + sin(ph) * size.x * 0.28
	var dir = 1.0 if cos(ph) >= 0.0 else -1.0
	_lazaro_flip = dir < 0.0
	for i in 5:
		var off = 30.0 + i * 16.0
		var lx = _lazaro_x - dir * off
		var a = 0.55 - i * 0.1
		draw_line(Vector2(lx, _ground() - 20 - i * 14), Vector2(lx - dir * (30.0 + i * 6.0), _ground() - 20 - i * 14), Color(_accent, a), 3.0)
	for i in 4:
		var q = fposmod(_t * 2.0 + i * 0.25, 1.0)
		draw_circle(Vector2(_lazaro_x - dir * (18 + q * 40), _ground() - 4 - q * 10), 3.0 + q * 5.0, Color(1, 1, 1, 0.35 * (1.0 - q)))
	_text(Vector2(size.x * 0.5, 24), "VELOCIDAD DE MOVIMIENTO", 18, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "»»»", 22, Color(_accent, 0.5 + 0.5 * sin(_t * 8.0)))

func _demo_blindaje_compuesto() -> void:
	var p = _loop(2.4)
	var hc = _hero_center()
	var travel = _span(p, 0.0, 0.4)
	var bx = lerpf(size.x * 0.95, hc.x + 50.0, travel)
	if travel < 1.0:
		_bullet(Vector2(bx, hc.y), RED, 5.0)
	var hit = _span(p, 0.4, 0.8)
	if p >= 0.4 and p < 0.85:
		var a = 1.0 - hit
		draw_arc(hc, 66.0, -1.0, 1.0, 24, Color(_accent, 0.35 + 0.65 * a), 6.0)
		draw_arc(hc, 74.0, -0.8, 0.8, 24, Color(_accent, 0.25 * a), 10.0)
		_text(hc + Vector2(120, -40 - hit * 24), "-10", 22, Color(0.7, 0.7, 0.7, a * 0.7))
		_text(hc + Vector2(120, -10 - hit * 24), "-8", 28, Color(_accent, a))
	_text(Vector2(size.x * 0.5, 24), "DEFENSA", 18, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "menos daño recibido", 14, Color(1, 1, 1, 0.6))

func _shoot_scene(rate: float, big: bool, number: String) -> void:
	var hc = _hero_center()
	var ex = _enemy_x()
	var hit_phase = fposmod(_t * rate, 1.0)
	var flash = 1.0 - _span(hit_phase, 0.0, 0.25)
	_enemy(Vector2(ex + sin(_t * 30.0) * flash * 2.0, _ground() - 24), 1.0, Color("#7B3F4A"), flash * 0.7)
	var count = int(rate * 1.2) + 2
	for i in count:
		var q = fposmod(_t * rate + float(i) / float(count), 1.0)
		var bx = lerpf(hc.x + 50.0, ex - 22.0, q)
		_bullet(Vector2(bx, hc.y - 6), _accent, 6.0 if big else 4.0)
	_text(Vector2(ex, _ground() - 70 - hit_phase * 26), number, 24 if big else 18, Color(GOLD, 1.0 - hit_phase))

func _demo_sistema_ataque() -> void:
	_shoot_scene(1.6, true, "12")
	_text(Vector2(size.x * 0.5, 24), "DAÑO DE TODAS LAS ARMAS", 18, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "▲ más daño por golpe", 14, Color(1, 1, 1, 0.6))

func _demo_sinapsis_acelerada() -> void:
	_shoot_scene(4.5, false, "")
	var hc = _hero_center()
	var q = fposmod(_t * 4.5, 1.0)
	draw_arc(hc + Vector2(34, -6), 12.0, 0.0, TAU * q, 20, Color(_accent, 0.9), 3.0)
	_text(Vector2(size.x * 0.5, 24), "VELOCIDAD DE ATAQUE", 18, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "más disparos por segundo", 14, Color(1, 1, 1, 0.6))

func _demo_balistica_predictiva() -> void:
	var p = _loop(3.0)
	var hc = _hero_center()
	var ey = _ground() - 70 + sin(_t * 1.6) * 34
	var vy = cos(_t * 1.6) * 34.0
	var ex = _enemy_x()
	_enemy(Vector2(ex, ey), 1.0, Color("#7B3F4A"))
	var aim = Vector2(ex - 4.0, ey + vy * 0.7)
	for i in 10:
		var a = hc.lerp(aim, float(i) / 10.0)
		if i % 2 == 0:
			draw_circle(a, 1.6, Color(_accent, 0.7))
	draw_arc(aim, 16.0, 0.0, TAU, 24, Color(_accent, 0.95), 2.0)
	draw_line(aim + Vector2(-24, 0), aim + Vector2(24, 0), Color(_accent, 0.95), 2.0)
	draw_line(aim + Vector2(0, -24), aim + Vector2(0, 24), Color(_accent, 0.95), 2.0)
	if p > 0.55:
		var k = _span(p, 0.55, 1.0)
		_text(Vector2(ex - 10, ey - 46 - k * 20), "¡CRÍTICO! 24", 22, Color(_accent, 1.0 - k))
		for i in 8:
			var ang = i * TAU / 8.0
			draw_line(aim + Vector2.from_angle(ang) * (12 + k * 10), aim + Vector2.from_angle(ang) * (22 + k * 22), Color(_accent, 1.0 - k), 2.0)
	_text(Vector2(size.x * 0.5, 24), "PROBABILIDAD DE CRÍTICO", 18, Color(_accent, 0.9))

# =========================== RECURSOS ===========================

# Un enemigo muere y suelta botín que viaja hasta Lázaro.
func _loot_scene(kind: String, label: String) -> void:
	var p = _loop(3.2)
	var hc = _hero_center()
	var ex = _enemy_x()
	var epos = Vector2(ex, _ground() - 24)
	if p < 0.18:
		_enemy(epos, 1.0, Color("#7B3F4A"), _span(p, 0.1, 0.18))
	elif p < 0.3:
		var k = _span(p, 0.18, 0.3)
		draw_arc(epos, 20.0 + k * 40.0, 0.0, TAU, 24, Color(1, 1, 1, 1.0 - k), 3.0)
	for i in 6:
		var t0 = 0.22 + i * 0.03
		var burst = _ease(_span(p, t0, t0 + 0.14))
		var fly = _ease(_span(p, t0 + 0.2, t0 + 0.5))
		if p < t0:
			continue
		var start = epos + Vector2((i - 2.5) * 14.0, -burst * (24.0 + (i % 3) * 10.0))
		var at = start.lerp(hc, fly)
		var alpha = 1.0 - _span(p, 0.86, 0.95)
		if kind == "coin":
			_coin(at, 20.0, alpha)
		else:
			_meat(at, 7.0, alpha)
	var pop = _span(p, 0.55, 0.95)
	if pop > 0.0:
		_text(hc + Vector2(0, -104 - pop * 18), label, 24, Color(_accent, 1.0 - _span(p, 0.8, 0.97)))

func _demo_compactador() -> void:
	_loot_scene("coin", "+2% CHATARRA")
	_text(Vector2(size.x * 0.5, 24), "CHATARRA POR COMBATE", 18, Color(_accent, 0.9))

func _demo_biomasa_eficiente() -> void:
	_loot_scene("meat", "+2% CARNE")
	_text(Vector2(size.x * 0.5, 24), "CARNE AL DERROTAR ENEMIGOS", 18, Color(_accent, 0.9))

func _demo_imanes_industriales() -> void:
	var p = _loop(3.4)
	var hc = _hero_center()
	var ring = lerpf(30.0, 190.0, _ease(_span(p, 0.1, 0.75)))
	var alpha = 1.0 - _span(p, 0.8, 1.0)
	var segs = 24
	for i in segs:
		if i % 2 == 0:
			draw_arc(hc, ring, i * TAU / segs, (i + 1) * TAU / segs, 6, Color(_accent, 0.9 * alpha), 3.0)
	for i in 9:
		var ang = i * 2.399 + 0.6
		var dist = 70.0 + (i % 4) * 36.0
		var origin = hc + Vector2(cos(ang) * dist * 1.15, sin(ang) * dist * 0.5 - 6.0)
		var pull = _ease(clampf((ring - dist) / 50.0, 0.0, 1.0))
		var at = origin.lerp(hc + Vector2(0, -20), pull)
		if i % 2 == 0:
			_coin(at, 16.0, alpha)
		else:
			_meat(at, 6.0, alpha)
	_text(Vector2(size.x * 0.5, 24), "RADIO DE ATRACCIÓN", 18, Color(_accent, 0.9))

func _demo_recuperacion_restos() -> void:
	var p = _loop(3.0)
	var hc = _hero_center()
	var epos = Vector2(_enemy_x(), _ground() - 24)
	if p < 0.2:
		_enemy(epos, 1.0, Color("#7B3F4A"), _span(p, 0.1, 0.2))
	else:
		var k = _ease(_span(p, 0.2, 0.45))
		_coin(epos + Vector2(-36, -k * 30.0), 20.0)
		_meat(epos + Vector2(0, -k * 44.0), 8.0)
		# el objeto extra: una caja con "?" que se agrega gracias a la mejora
		var box = _ease(_span(p, 0.4, 0.6))
		var bc = epos + Vector2(38, -box * 36.0)
		var s = 26.0 * box
		draw_rect(Rect2(bc - Vector2(s, s) / 2.0, Vector2(s, s)), Color(_accent, 0.9))
		draw_rect(Rect2(bc - Vector2(s, s) / 2.0, Vector2(s, s)), Color.WHITE, false, 2.0)
		if box > 0.8:
			_text(bc + Vector2(0, 8), "?", 22, Color.BLACK)
			_text(hc + Vector2(60, -70), "+1% DROP", 22, Color(_accent, 1.0 - _span(p, 0.8, 1.0)))
	_text(Vector2(size.x * 0.5, 24), "CAÍDA DE OBJETOS Y CARNE", 18, Color(_accent, 0.9))

func _demo_escaner_objetivos() -> void:
	var p = _loop(3.6)
	var rc = Vector2(size.x * 0.76, _ground() - 36)
	var rr = 62.0
	draw_circle(rc, rr, Color(_accent, 0.08))
	draw_arc(rc, rr, 0.0, TAU, 32, Color(_accent, 0.6), 2.0)
	draw_arc(rc, rr * 0.55, 0.0, TAU, 24, Color(_accent, 0.3), 1.0)
	var ang = _t * 2.6
	for i in 8:
		draw_line(rc, rc + Vector2.from_angle(ang - i * 0.05) * rr, Color(_accent, 0.5 - i * 0.06), 3.0)
	var found = _span(p, 0.35, 0.5)
	if found > 0.0:
		var ep = rc + Vector2(14, -10)
		draw_circle(ep, 10.0 + found * 4.0, Color("#B0405A"))
		draw_arc(ep, 16.0 + found * 4.0, 0.0, TAU, 20, GOLD, 2.0)
		draw_colored_polygon(PackedVector2Array([ep + Vector2(-8, -20), ep + Vector2(8, -20), ep + Vector2(0, -30)]), GOLD)
		_text(ep + Vector2(-56, -26), "¡ÉLITE!", 20, Color(GOLD, 0.6 + 0.4 * sin(_t * 8.0)))
	_text(Vector2(size.x * 0.5, 24), "ENEMIGOS ÉLITE", 18, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "+1% de aparición por nivel", 14, Color(1, 1, 1, 0.6))

# =========================== PROTOCOLOS ===========================

func _demo_circuito_emergencia() -> void:
	var p = _loop(3.6)
	var hc = _hero_center()
	for hit_at in [0.2, 0.62]:
		var travel = _span(p, hit_at - 0.18, hit_at)
		if travel > 0.0 and travel < 1.0:
			_bullet(Vector2(lerpf(size.x * 0.95, hc.x + 56.0, travel), hc.y), RED, 5.0)
	var first = p >= 0.2 and p < 0.6
	if p < 0.2 or first:
		var a = 0.4 + 0.6 * (1.0 - _span(p, 0.2, 0.6)) if p >= 0.2 else 0.5 + 0.2 * sin(_t * 4.0)
		draw_circle(hc, 66.0, Color(_accent, 0.12 * a))
		draw_arc(hc, 66.0, 0.0, TAU, 32, Color(_accent, a), 3.0)
	if first:
		_text(hc + Vector2(126, -30 - _span(p, 0.2, 0.6) * 20), "-5", 28, Color(_accent, 1.0 - _span(p, 0.35, 0.6)))
		_text(hc + Vector2(126, 0), "-50%", 16, Color(_accent, 0.9))
	if p >= 0.62 and p < 0.95:
		_text(hc + Vector2(126, -30 - _span(p, 0.62, 0.95) * 20), "-10", 28, Color(RED, 1.0 - _span(p, 0.75, 0.95)))
	_text(Vector2(size.x * 0.5, 24), "PRIMER GOLPE DE CADA SALA", 16, Color(_accent, 0.9))

func _demo_reparacion_autonoma() -> void:
	var p = _loop(3.2)
	var hc = _hero_center()
	var r = Rect2(hc.x - 70, _ground() - 150, 140, 14)
	var ratio = lerpf(0.45, 0.6, _ease(_span(p, 0.5, 0.8)))
	_bar(r, ratio, _accent)
	_heart(r.position + Vector2(-16, 7), 8.0, RED)
	if p > 0.15 and p < 0.5:
		var a = minf(_span(p, 0.15, 0.25), 1.0 - _span(p, 0.4, 0.5))
		_text(Vector2(size.x * 0.68, 90), "SALA LIMPIA", 24, Color(GOLD, a))
	if p > 0.5:
		_text(r.position + Vector2(r.size.x + 54, 14 - _span(p, 0.5, 1.0) * 18), "+3 HP", 22, Color(_accent, 1.0 - _span(p, 0.7, 1.0)))
	_text(Vector2(size.x * 0.5, 24), "CURACIÓN AL LIMPIAR UNA SALA", 16, Color(_accent, 0.9))

func _demo_nucleo_vampirico() -> void:
	var p = _loop(3.6)
	var hc = _hero_center()
	var pips = clampi(int(_span(p, 0.0, 0.6) * 10.0) + 1, 0, 10)
	for i in 10:
		var on = i < pips
		draw_rect(Rect2(size.x * 0.5 - 100.0 + i * 20, 40, 14, 14), _accent if on else Color(1, 1, 1, 0.15))
	_text(Vector2(size.x * 0.5, 74), "10 ENEMIGOS = 1 COÁGULO", 14, Color(1, 1, 1, 0.65))
	if p > 0.6:
		var fly = _ease(_span(p, 0.65, 0.9))
		var cpos = Vector2(size.x * 0.7, _ground() - 30).lerp(hc, fly)
		draw_circle(cpos, 9.0, _accent)
		draw_circle(cpos + Vector2(-3, -3), 3.0, Color(1, 0.7, 0.75))
		if p > 0.9:
			_text(hc + Vector2(0, -106), "+2 HP", 24, Color(_accent, 1.0 - _span(p, 0.93, 1.0)))

func _demo_sobrecarga() -> void:
	var p = _loop(3.6)
	var hc = _hero_center()
	var live = 1.0 - _span(p, 0.1, 0.8)
	var active = p > 0.1 and p < 0.8
	if active:
		draw_arc(hc, 70.0, -PI / 2.0, -PI / 2.0 + TAU * live, 40, _accent, 5.0)
		_text(hc + Vector2(120, -70), "+20% DAÑO", 22, Color(_accent, 0.7 + 0.3 * sin(_t * 9.0)))
	var ex = _enemy_x()
	_enemy(Vector2(ex, _ground() - 24), 1.0, Color("#7B3F4A"))
	for i in 4:
		var q = fposmod(_t * 2.0 + i * 0.25, 1.0)
		_bullet(Vector2(lerpf(hc.x + 50.0, ex - 22.0, q), hc.y - 6), _accent if active else Color(1, 1, 1, 0.7), 7.0 if active else 4.0)
	_text(Vector2(size.x * 0.5, 24), "PRIMEROS 6 SEGUNDOS DE CADA COMBATE", 16, Color(_accent, 0.9))

func _demo_reflejo_sintetico() -> void:
	var p = _loop(3.0)
	var hc = _hero_center()
	var dash = _ease(_span(p, 0.2, 0.4))
	_lazaro_x = _hero_x() + dash * size.x * 0.22
	if p > 0.2:
		var ghost = Vector2(_hero_x(), hc.y)
		var a = 0.5 * (1.0 - _span(p, 0.7, 0.95))
		draw_circle(ghost, 26.0, Color(_accent, a * 0.5))
		draw_arc(ghost, 34.0, 0.0, TAU, 24, Color(_accent, a), 2.0)
		var q = _span(p, 0.45, 0.85)
		if q > 0.0 and q < 1.0:
			_bullet(Vector2(lerpf(ghost.x + 30, _enemy_x() - 22, q), ghost.y - 6), Color(_accent, 0.7), 3.0)
	_enemy(Vector2(_enemy_x(), _ground() - 24), 1.0, Color("#7B3F4A"))
	_text(Vector2(size.x * 0.5, 24), "CADA DASH DEJA UN HOLOGRAMA", 16, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "repite tu ataque al 50%", 14, Color(1, 1, 1, 0.6))

func _demo_enjambre_residual() -> void:
	var p = _loop(3.4)
	var hc = _hero_center()
	var ex = _enemy_x()
	var epos = Vector2(ex, _ground() - 24)
	_enemy(epos, 1.0, Color("#7B3F4A"), 1.0 - _span(p, 0.45, 0.6) if p > 0.45 and p < 0.6 else 0.0)
	var orbit = hc + Vector2(cos(_t * 3.0) * 58.0, sin(_t * 3.0) * 26.0 - 40.0)
	var dive = _ease(_span(p, 0.3, 0.5)) * (1.0 - _ease(_span(p, 0.6, 0.85)))
	var bee = orbit.lerp(epos + Vector2(-20, -10), dive)
	draw_circle(bee, 7.0, _accent)
	draw_rect(Rect2(bee + Vector2(-3, -3), Vector2(3, 6)), Color.BLACK)
	draw_rect(Rect2(bee + Vector2(1, -3), Vector2(3, 6)), Color.BLACK)
	var wing = sin(_t * 40.0) * 3.0
	draw_circle(bee + Vector2(-3, -8 - wing), 4.0, Color(1, 1, 1, 0.6))
	draw_circle(bee + Vector2(3, -8 + wing), 4.0, Color(1, 1, 1, 0.6))
	_text(Vector2(size.x * 0.5, 24), "UNA ABEJA TE ACOMPAÑA", 16, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "ataca al enemigo que golpeas", 14, Color(1, 1, 1, 0.6))

func _demo_blindaje_reactivo() -> void:
	var p = _loop(3.6)
	var hc = _hero_center()
	var travel = _span(p, 0.0, 0.18)
	if travel > 0.0 and travel < 1.0:
		_bullet(Vector2(lerpf(size.x * 0.95, hc.x + 56.0, travel), hc.y), RED, 5.0)
	if p >= 0.18 and p < 0.5:
		var left = 1.0 - _span(p, 0.18, 0.5)
		draw_arc(hc, 68.0, -PI / 2.0, -PI / 2.0 + TAU * left, 40, _accent, 5.0)
		_text(hc + Vector2(120, -70), "+2 DEFENSA", 22, Color(_accent, 0.8 + 0.2 * sin(_t * 8.0)))
	var cd = _span(p, 0.5, 1.0)
	if p >= 0.5:
		_bar(Rect2(size.x * 0.5 - 20.0, 90, 180, 10), cd, _accent.darkened(0.3))
		_text(Vector2(size.x * 0.5 + 70.0, 120), "RECARGA 7 s", 14, Color(1, 1, 1, 0.6))
	_text(Vector2(size.x * 0.5, 24), "TRAS UN GOLPE: DEFENSA 3 SEGUNDOS", 16, Color(_accent, 0.9))

func _demo_furia_de_titanio() -> void:
	var hc = _hero_center()
	var r = Rect2(hc.x - 70, _ground() - 150, 140, 14)
	_bar(r, 0.22 + 0.03 * sin(_t * 6.0), _accent)
	draw_line(r.position + Vector2(r.size.x * 0.3, -4), r.position + Vector2(r.size.x * 0.3, 18), Color.WHITE, 2.0)
	_text(r.position + Vector2(r.size.x * 0.3, -10), "30%", 12, Color(1, 1, 1, 0.8))
	var ex = _enemy_x()
	_enemy(Vector2(ex, _ground() - 24), 1.0, Color("#7B3F4A"))
	for i in 6:
		var q = fposmod(_t * 5.0 + i / 6.0, 1.0)
		_bullet(Vector2(lerpf(hc.x + 50.0, ex - 22.0, q), hc.y - 6), _accent, 4.0)
	_text(Vector2(size.x * 0.5, 24), "CON POCA VIDA: +35% VEL. DE ATAQUE", 16, Color(_accent, 0.9))

func _demo_reciclaje_instantaneo() -> void:
	var p = _loop(3.2)
	var hc = _hero_center()
	var bin = Vector2(size.x * 0.72, _ground() - 30)
	draw_rect(Rect2(bin - Vector2(34, 30), Vector2(68, 60)), Color(0.1, 0.2, 0.24))
	draw_rect(Rect2(bin - Vector2(34, 30), Vector2(68, 60)), _accent, false, 2.0)
	_text(bin + Vector2(0, 52), "RECICLADOR", 12, Color(1, 1, 1, 0.6))
	var slide = _ease(_span(p, 0.1, 0.45))
	if p < 0.5:
		var at = hc.lerp(bin, slide) + Vector2(0, -slide * 20.0 - 20.0)
		draw_rect(Rect2(at - Vector2(10, 10), Vector2(20, 20)), Color("#8D6BB0"))
		draw_rect(Rect2(at - Vector2(10, 10), Vector2(20, 20)), Color.WHITE, false, 1.5)
	if p > 0.5:
		var k = _span(p, 0.5, 1.0)
		_coin(bin + Vector2(-14, -34 - k * 30.0), 22.0, 1.0 - k)
		_coin(bin + Vector2(14, -34 - k * 40.0), 22.0, 1.0 - k)
		_text(bin + Vector2(0, -76 - k * 20.0), "+40", 26, Color(_accent, 1.0 - k))
	_text(Vector2(size.x * 0.5, 24), "UNA PIEZA POR ZONA = CHATARRA", 16, Color(_accent, 0.9))

func _demo_arma_auxiliar() -> void:
	var p = _loop(2.4)
	var hc = _hero_center()
	var ex = _enemy_x()
	var epos = Vector2(ex, _ground() - 24)
	_enemy(epos, 1.0, Color("#7B3F4A"), 1.0 - _span(p, 0.35, 0.5) if p > 0.35 and p < 0.5 else 0.0)
	var gun = hc + Vector2(cos(_t * 1.6) * 46.0, -62.0 + sin(_t * 2.4) * 6.0)
	var aim = (epos - gun).normalized()
	draw_rect(Rect2(gun - Vector2(5, 5), Vector2(10, 10)), Color("c8ced6"))
	draw_line(gun + aim * 3.0, gun + aim * 14.0, Color("c8ced6"), 4.0)
	draw_circle(gun + aim * 14.0, 2.0, _accent)
	var travel = _span(p, 0.1, 0.4)
	if travel > 0.0 and travel < 1.0:
		_bullet(gun.lerp(epos, travel), _accent, 4.0)
	_text(Vector2(size.x * 0.5, 24), "UN CAÑÓN TE ACOMPAÑA Y DISPARA SOLO", 16, Color(_accent, 0.9))
	_text(Vector2(size.x * 0.5, 44), "40% de tu daño · no ocupa slot", 14, Color(1, 1, 1, 0.6))

func _demo_impulso_cinetico() -> void:
	var p = _loop(3.0)
	var hc = _hero_center()
	var ex = _enemy_x()
	_enemy(Vector2(ex, _ground() - 24), 1.0, Color("#7B3F4A"))
	var dash = _span(p, 0.0, 0.25)
	if dash > 0.0 and dash < 1.0:
		for i in 4:
			draw_line(hc + Vector2(-30.0 - i * 18.0, -10.0 + i * 5.0), hc + Vector2(-60.0 - i * 18.0, -10.0 + i * 5.0), Color(_accent, 0.6), 3.0)
	var charged = p > 0.25 and p < 0.85
	if charged:
		draw_arc(hc, 52.0, PI * 1.05, PI * 1.95, 24, _accent, 4.0)
		for i in 4:
			var q = fposmod(_t * 4.0 + i / 4.0, 1.0)
			_bullet(Vector2(lerpf(hc.x + 50.0, ex - 22.0, q), hc.y - 6), _accent, 7.0)
		_text(hc + Vector2(120, -70), "+50% DAÑO", 22, Color(_accent, 0.8 + 0.2 * sin(_t * 8.0)))
	_text(Vector2(size.x * 0.5, 24), "TRAS UN DASH: +50% DE DAÑO POR 2 SEGUNDOS", 16, Color(_accent, 0.9))

func _demo_cosecha_macabra() -> void:
	var p = _loop(3.2)
	var hc = _hero_center()
	var kills = int(floor(_span(p, 0.0, 0.7) * 8.0))
	var x0 = size.x * 0.5 - 8 * 11.0
	for i in 8:
		var on = i < kills
		draw_rect(Rect2(Vector2(x0 + i * 22.0, 80), Vector2(16, 16)), Color(_accent, 0.9) if on else Color(1, 1, 1, 0.15))
	if p > 0.72:
		var rise = _span(p, 0.72, 1.0)
		_text(hc + Vector2(0, -80.0 - rise * 40.0), "+3 CARNE", 24, Color(_accent, 1.0 - rise * 0.6))
	_text(Vector2(size.x * 0.5, 24), "CADA 8 BAJAS: +3 DE CARNE", 16, Color(_accent, 0.9))
