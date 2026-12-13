class_name EnemyDrops
extends RefCounted
# Qué piezas puede soltar cada enemigo y con qué probabilidad.
#
# Cada enemigo tiene una tabla de piezas con un peso de afinidad (qué tanto tiene sentido por lo que
# es: la cabeza de perro la da el perro, la sierra el carpintero, el badajo el campanero...) y un
# presupuesto: cuántas piezas suelta en promedio por muerte. El presupuesto se reparte entre las
# piezas según peso x utilidad de la pieza en la zona y la sala, y cada pieza se tira por separado,
# así que un enemigo puede soltar 0, 1 o (raro) 2 piezas a la vez, ninguna con probabilidad alta.
#
# Utilidad por zona: las piezas tienen un tier (1 básica, 2 media, 3 fuerte) y una zona mínima. En la
# zona 1 pesan más las básicas y a medida que se avanza de sala y de zona sube el peso de las fuertes.
# Los enemigos que no aparecen aquí (invocados) usan el pozo general de EnemyBase.all_items.
# La clave es el nombre del archivo de la escena del enemigo, sin extensión.

const W := "res://Art/Items/Weapons/"
const B := "res://Art/Items/Player/Body/"
const A := "res://Art/Items/Player/Arms/"
const L := "res://Art/Items/Player/Legs/"
const C := "res://Art/Items/Crypt/"

const LICUADORA := W + "Item1.tres"
const AGUIJON := W + "Item2.tres"
const CEREBRO := W + "Item3.tres"
const CABEZA_PERRO := W + "Item4.tres"
const PULMONES := W + "Item5.tres"
const MOTO := W + "Item6.tres"
const COLMENA := W + "Item7_Colmena.tres"
const CABEZA_HUMANA := W + "Item8_CabezaHumana.tres"
const SIERRA := W + "Item9_SierraCircular.tres"
const BATERIA := W + "Item10_Bateria.tres"
const GASOLINA := W + "Item11_Gasolina.tres"
const NITROGENO := W + "Item12_Nitrogeno.tres"

const TORSO_MUSCULOSO := B + "Item2_TorsoBlindado.tres"
const TORSO_CANINO := B + "Item3_TorsoEspinado.tres"
const TORSO_LIGERO := B + "Item4_TorsoLigero.tres"
const TORSO_GORDO := B + "Item5_TorsoGordo.tres"
const BRAZO_MUSCULOSO := A + "Item2_BrazoReforzado.tres"
const BRAZO_LIGERO := A + "Item3_BrazoLigero.tres"
const BRAZO_CANINO := A + "Item4_BrazoArmado.tres"
const BRAZO_GORDO := A + "Item5_BrazoGordo.tres"
const PIERNAS_LIGERAS := L + "Item2_PiernasRodantes.tres"
const PIERNAS_CANINAS := L + "Item3_PiernasCaninas.tres"
const PIERNAS_MUSCULOSAS := L + "Item4_PiernasBionicas.tres"
const PIERNAS_GORDAS := L + "Item5_PiernasGordas.tres"

const BADAJO := C + "badajo_requiem.tres"
const CORAZON := C + "corazon_petreo.tres"
const TENDON := C + "tendon_necrotico.tres"
const GLANDULA := C + "glandula_toxica.tres"
const LAPIDA := C + "placa_funeraria.tres"
const LENTE := C + "lente_sepulcral.tres"
const PANAL := C + "panal_cadaverico.tres"
const MANDIBULA := C + "mandibula_carnivora.tres"

# Cuánto aporta cada pieza: 1 básica (las que sirven desde la primera sala), 2 media, 3 fuerte.
const TIER := {
	LICUADORA: 1, AGUIJON: 1, BATERIA: 1, GASOLINA: 1, NITROGENO: 1,
	TORSO_CANINO: 1, TORSO_LIGERO: 1, BRAZO_MUSCULOSO: 1, BRAZO_LIGERO: 1, BRAZO_CANINO: 1,
	PIERNAS_LIGERAS: 1, PIERNAS_CANINAS: 1,
	CEREBRO: 2, CABEZA_PERRO: 2, PULMONES: 2, MOTO: 2, COLMENA: 2, CABEZA_HUMANA: 2, SIERRA: 2,
	TORSO_MUSCULOSO: 2, PIERNAS_MUSCULOSAS: 2, BRAZO_GORDO: 2,
	BADAJO: 2, GLANDULA: 2, LENTE: 2, MANDIBULA: 2, PANAL: 2,
	CORAZON: 3, LAPIDA: 3, TENDON: 3, TORSO_GORDO: 3, PIERNAS_GORDAS: 3,
}

# Primera zona donde puede caer la pieza: los ítems de la cripta y el set gordo no salen en la zona 1.
const MIN_ZONE := {
	TORSO_GORDO: 2, BRAZO_GORDO: 2, PIERNAS_GORDAS: 2,
	BADAJO: 2, CORAZON: 2, TENDON: 2, GLANDULA: 2, LAPIDA: 2, LENTE: 2, PANAL: 2, MANDIBULA: 2,
}

# Utilidad de cada tier según la zona (se multiplica por el peso de afinidad del enemigo).
const ZONE_TIER_FIT := {
	1: {1: 1.2, 2: 1.0, 3: 0.0},
	2: {1: 0.6, 2: 1.0, 3: 1.2},
	3: {1: 0.4, 2: 0.9, 3: 1.4},
}

# Piezas esperadas por muerte de un enemigo normal, según la zona (la cripta y el Núcleo tienen
# más enemigos por sala y piezas más fuertes, así que cada muerte rinde un poco menos).
const ZONE_BUDGET := {1: 1.0, 2: 0.62, 3: 0.8}
const ELITE_BUDGET_MULT := 1.8
const RESTOS_BONUS_MULT := 3.0
const MAX_ITEM_CHANCE := 0.12
const MAX_DROPS := 2
const MAX_DROPS_ELITE := 3

# Jefes: una pieza garantizada de su zona y probabilidad de una segunda.
const BOSS_TIER_FIT := {
	1: {1: 0.8, 2: 1.6, 3: 0.0},
	2: {1: 0.3, 2: 1.0, 3: 1.6},
	3: {1: 0.2, 2: 1.0, 3: 2.5},
}
const BOSS_NEW_ZONE_BONUS := 2.0
const BOSS_SECOND_CHANCE := {1: 0.35, 2: 0.5, 3: 0.6}

# Piezas esperadas por muerte (antes de la zona).
const BUDGET := {
	# Zona 1 (laboratorio) y Núcleo
	"EnemyFollower": 0.30, "EnemyShooter": 0.45, "EnemyTank": 0.80, "EnemyTurret": 0.40,
	"EnemyTurretLaser": 0.40, "EnemyTurretHoming": 0.40, "EnemySummoner": 0.70,
	# Rediseño
	"EnemyKamikaze": 0.30, "EnemyKiter": 0.40, "EnemyShielder": 0.50, "EnemyWanderingArm": 0.30,
	"EnemyHollowTorso": 0.55, "EnemyLazarusEcho": 0.50,
	# Zona 2 (cripta)
	"CryptBellKeeper": 0.55, "CryptGargoyle": 0.45, "CryptGhoul": 0.30, "CryptCentipede": 0.45,
	"CryptDeathSquad": 0.45, "CryptLaserEye": 0.55, "CryptDeadBeekeeperSummoner": 0.70, "CryptFleshBee": 0.10,
}

# Afinidad de cada enemigo con cada pieza: 3 su pieza característica, 2 muy relacionada, 1 relacionada,
# 0.5 comodín. Los ítems que todavía no existen en la zona se descartan solos (MIN_ZONE).
const DROPS := {
	# Zona 1 (laboratorio)
	"EnemyFollower": {
		CABEZA_PERRO: 3.0, TORSO_CANINO: 2.0, BRAZO_CANINO: 2.0, PIERNAS_CANINAS: 2.0, PULMONES: 1.0,
		NITROGENO: 1.0, AGUIJON: 1.0, BRAZO_LIGERO: 0.5, PIERNAS_LIGERAS: 0.5, TORSO_LIGERO: 0.5,
		MANDIBULA: 1.0, TENDON: 0.5,
	},
	"EnemyShooter": {
		SIERRA: 3.0, BRAZO_MUSCULOSO: 2.0, PIERNAS_MUSCULOSAS: 1.5, TORSO_MUSCULOSO: 1.0, LICUADORA: 1.0,
		AGUIJON: 1.0, BRAZO_CANINO: 1.0, BATERIA: 0.5, LAPIDA: 0.5, LENTE: 0.5, CORAZON: 0.5,
	},
	"EnemyTank": {
		MOTO: 3.0, BATERIA: 2.0, TORSO_MUSCULOSO: 2.0, PIERNAS_MUSCULOSAS: 2.0, LICUADORA: 1.5, GASOLINA: 1.0,
		BRAZO_MUSCULOSO: 1.0, SIERRA: 1.0, TORSO_GORDO: 1.0, CORAZON: 1.5, BRAZO_GORDO: 1.0, PIERNAS_GORDAS: 0.5,
	},
	"EnemyTurret": {
		GASOLINA: 3.0, NITROGENO: 2.0, BATERIA: 2.0, AGUIJON: 1.0, PULMONES: 1.0, PIERNAS_LIGERAS: 1.0,
		TORSO_LIGERO: 0.5, LENTE: 1.0,
	},
	"EnemyTurretLaser": {
		BATERIA: 3.0, NITROGENO: 2.0, LENTE: 1.5, CEREBRO: 1.0, AGUIJON: 1.0, GASOLINA: 1.0,
	},
	"EnemyTurretHoming": {
		GASOLINA: 3.0, NITROGENO: 2.0, CEREBRO: 1.0, COLMENA: 1.0, BATERIA: 1.0, LENTE: 1.0,
	},
	"EnemySummoner": {
		CEREBRO: 2.5, CABEZA_HUMANA: 2.5, PULMONES: 2.0, COLMENA: 2.0, LICUADORA: 1.5, TORSO_LIGERO: 1.5,
		AGUIJON: 1.0, BRAZO_LIGERO: 1.0, PANAL: 1.0, BADAJO: 0.5,
	},
	# Enemigos nuevos
	"EnemyKamikaze": {
		GASOLINA: 3.0, NITROGENO: 2.0, PIERNAS_LIGERAS: 2.0, BATERIA: 1.5, PULMONES: 1.0, TORSO_LIGERO: 1.0,
		MOTO: 1.0, GLANDULA: 1.5,
	},
	"EnemyKiter": {
		AGUIJON: 3.0, BRAZO_LIGERO: 2.0, PIERNAS_LIGERAS: 2.0, TORSO_LIGERO: 2.0, CEREBRO: 1.5, COLMENA: 1.0,
		CABEZA_PERRO: 1.0, LENTE: 1.0, PIERNAS_CANINAS: 1.0, TENDON: 1.5,
	},
	"EnemyShielder": {
		TORSO_MUSCULOSO: 3.0, BRAZO_MUSCULOSO: 2.0, PIERNAS_MUSCULOSAS: 2.0, SIERRA: 1.5, TORSO_CANINO: 1.0,
		BRAZO_GORDO: 1.5, TORSO_GORDO: 1.0, LAPIDA: 1.5, CORAZON: 1.0, LICUADORA: 1.0,
	},
	"EnemyWanderingArm": {
		BRAZO_GORDO: 2.5, BRAZO_CANINO: 2.0, BRAZO_LIGERO: 2.0, BRAZO_MUSCULOSO: 2.0, LICUADORA: 1.0,
		AGUIJON: 1.0, TENDON: 1.0, MANDIBULA: 1.0,
	},
	"EnemyHollowTorso": {
		TORSO_GORDO: 3.0, TORSO_CANINO: 2.0, TORSO_LIGERO: 2.0, TORSO_MUSCULOSO: 2.0, PULMONES: 2.0,
		CORAZON: 2.0, CABEZA_HUMANA: 1.0,
	},
	"EnemyLazarusEcho": {
		CABEZA_HUMANA: 3.0, CEREBRO: 3.0, PIERNAS_GORDAS: 1.5, BADAJO: 2.0, LENTE: 1.5, CABEZA_PERRO: 1.0,
		PIERNAS_LIGERAS: 1.0, PIERNAS_MUSCULOSAS: 1.0, TENDON: 1.0, AGUIJON: 1.0,
	},
	# Zona 2 (cripta): cada una suelta primero la pieza que dice su descripción en el códice; el set
	# gordo sale de las más pesadas.
	"CryptBellKeeper": {
		BADAJO: 3.0, PULMONES: 1.5, CEREBRO: 1.5, CORAZON: 1.0, CABEZA_HUMANA: 1.5, LENTE: 1.0,
	},
	"CryptGargoyle": {
		CORAZON: 3.0, PIERNAS_GORDAS: 2.0, TORSO_GORDO: 2.0, TORSO_MUSCULOSO: 1.5, BRAZO_GORDO: 1.5,
		LAPIDA: 1.5, SIERRA: 1.0, PIERNAS_MUSCULOSAS: 1.0, BRAZO_MUSCULOSO: 1.0,
	},
	"CryptGhoul": {
		TENDON: 3.0, TORSO_GORDO: 2.0, BRAZO_GORDO: 2.0, MANDIBULA: 1.5, PIERNAS_GORDAS: 1.5, CABEZA_PERRO: 1.0,
		PULMONES: 1.0, PIERNAS_CANINAS: 1.0, BRAZO_CANINO: 1.0,
	},
	"CryptCentipede": {
		GLANDULA: 3.0, MANDIBULA: 2.0, AGUIJON: 1.5, GASOLINA: 1.5, NITROGENO: 1.0, PIERNAS_CANINAS: 1.0,
		TENDON: 1.0, BRAZO_LIGERO: 1.0,
	},
	"CryptDeathSquad": {
		LAPIDA: 3.0, BRAZO_GORDO: 2.0, SIERRA: 1.5, BRAZO_MUSCULOSO: 1.5, TORSO_MUSCULOSO: 1.5, CORAZON: 1.5,
		LENTE: 1.0, BADAJO: 1.5, PIERNAS_MUSCULOSAS: 1.0,
	},
	"CryptLaserEye": {
		LENTE: 3.0, BATERIA: 1.5, CEREBRO: 2.0, NITROGENO: 1.0, CABEZA_HUMANA: 1.0, BADAJO: 1.0, CORAZON: 0.5,
	},
	"CryptDeadBeekeeperSummoner": {
		PANAL: 3.0, COLMENA: 3.0, AGUIJON: 2.0, MANDIBULA: 2.0, GLANDULA: 1.5, CEREBRO: 1.0, CABEZA_HUMANA: 1.0,
		BRAZO_LIGERO: 1.0,
	},
	# La abeja carnívora es invocada (no suelta nada), pero si aparece suelta suelta su mandíbula.
	"CryptFleshBee": {
		MANDIBULA: 3.0, AGUIJON: 1.0, PANAL: 1.0,
	},
}

static var _cache: Dictionary = {}

## True si el enemigo cuyo archivo de escena es scene_path tiene tabla propia.
static func has_table(scene_path: String) -> bool:
	return DROPS.has(scene_path.get_file().get_basename())

## Rutas de las piezas que puede soltar el enemigo (cualquier zona); vacío si no tiene tabla.
static func pool_for(scene_path: String) -> Array[ItemData]:
	var result: Array[ItemData] = []
	for path in DROPS.get(scene_path.get_file().get_basename(), {}):
		var item := _item(path)
		if item != null: result.append(item)
	return result

## Probabilidad de que cada pieza caiga en una muerte (ruta -> probabilidad) para ese enemigo, esa
## zona y esa sala del recorrido. Sirve para tirar los dados y para revisar el balance.
static func chances_for(scene_path: String, level: int, depth: int) -> Dictionary:
	var key := scene_path.get_file().get_basename()
	if not DROPS.has(key): return {}
	var weights := {}
	var total := 0.0
	var table: Dictionary = DROPS[key]
	for path in table:
		var w: float = float(table[path]) * _fit(path, level, depth)
		if w <= 0.0: continue
		weights[path] = w
		total += w
	if total <= 0.0: return {}
	var budget: float = float(BUDGET.get(key, 0.3)) * float(ZONE_BUDGET.get(clampi(level, 1, 3), 1.0))
	var result := {}
	for path in weights:
		result[path] = minf(MAX_ITEM_CHANCE, budget * weights[path] / total)
	return result

## Piezas que suelta un enemigo al morir: cada una se tira por separado (hasta MAX_DROPS).
## restos_bonus es el bonus de la mejora "recuperacion_restos" (0.01 por nivel).
static func roll(scene_path: String, level: int, depth: int, is_elite: bool, restos_bonus: float) -> Array[ItemData]:
	var mult := (ELITE_BUDGET_MULT if is_elite else 1.0) + restos_bonus * RESTOS_BONUS_MULT
	var won: Array[String] = []
	var chances := chances_for(scene_path, level, depth)
	for path in chances:
		if randf() < minf(MAX_ITEM_CHANCE * 1.5, float(chances[path]) * mult):
			won.append(path)
	won.shuffle()
	var limit := MAX_DROPS_ELITE if is_elite else MAX_DROPS
	var result: Array[ItemData] = []
	for path in won:
		if result.size() >= limit: break
		var item := _item(path)
		if item != null: result.append(item)
	return result

## Piezas que suelta un jefe de la zona dada: una garantizada y, con cierta probabilidad, una segunda.
static func roll_boss(level: int) -> Array[ItemData]:
	var zone := clampi(level, 1, 3)
	var weights := _boss_weights(zone)
	var result: Array[ItemData] = []
	var first := _pick_weighted(weights)
	if first != "":
		result.append(_item(first))
		weights.erase(first)
	if randf() < float(BOSS_SECOND_CHANCE.get(zone, 0.4)):
		var second := _pick_weighted(weights)
		if second != "": result.append(_item(second))
	return result

static func _fit(path: String, level: int, depth: int) -> float:
	var zone := clampi(level, 1, 3)
	if int(MIN_ZONE.get(path, 1)) > zone: return 0.0
	var tier: int = int(TIER.get(path, 2))
	var zone_fit: float = float(ZONE_TIER_FIT[zone][tier])
	return zone_fit * _depth_factor(tier, depth)

# Dentro de una zona, las salas del principio favorecen las piezas básicas y las del final las fuertes.
static func _depth_factor(tier: int, depth: int) -> float:
	var t := clampf((float(depth) - 1.0) / 9.0, 0.0, 1.0)
	match tier:
		1: return lerpf(1.25, 0.8, t)
		3: return lerpf(0.7, 1.3, t)
	return 1.0

static func _boss_weights(zone: int) -> Dictionary:
	var weights := {}
	for path in TIER:
		var min_zone := int(MIN_ZONE.get(path, 1))
		if min_zone > zone: continue
		var w: float = float(BOSS_TIER_FIT[zone][int(TIER[path])])
		if w <= 0.0: continue
		if min_zone == zone and zone > 1: w *= BOSS_NEW_ZONE_BONUS
		weights[path] = w
	return weights

static func _pick_weighted(weights: Dictionary) -> String:
	var total := 0.0
	for path in weights: total += float(weights[path])
	if total <= 0.0: return ""
	var pick := randf() * total
	for path in weights:
		pick -= float(weights[path])
		if pick <= 0.0: return path
	return weights.keys().back()

static func _item(path: String) -> ItemData:
	if _cache.has(path): return _cache[path]
	var item := load(path) as ItemData
	_cache[path] = item
	return item
