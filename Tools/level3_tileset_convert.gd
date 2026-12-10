@tool
# Convierte las salas Level3_* al tileset onirico (Tile_set_Area3_Onirico.tres).
# Parte de la escena original (git checkout) y solo reescribe el tileset y los
# datos de las 3 capas (Floor, Tile_Objects, Walls); el resto de la escena queda igual.
# Uso desde el editor:  load("res://Tools/level3_tileset_convert.gd").run()
extends RefCounted

const ROOMS_DIR := "res://Scenes/Rooms"
const NEW_TS_PATH := "res://Art/Tileset/Tile_set_Area3_Onirico.tres"
const HOLE := Vector2i(6, 0)
const SPHERE := Vector2i(8, 0)
const VOID := Vector2i(8, 1)
const STOOL := Vector2i(4, 0)

static func run() -> String:
	var base = ProjectSettings.globalize_path("res://")
	var uid_text = ResourceUID.id_to_text(ResourceLoader.get_resource_uid(NEW_TS_PATH))
	var d = DirAccess.open(ROOMS_DIR)
	var names = []
	for f in d.get_files():
		if f.begins_with("Level3_") and f.ends_with(".tscn"): names.append(f)
	names.sort()
	var res = []
	for n in names:
		var out = []
		OS.execute("git", ["-C", base, "checkout", "--", "Scenes/Rooms/" + n], out, true)
		var path = ROOMS_DIR + "/" + n
		var dd = conv_data(path, n)
		if dd.is_empty():
			res.append(n + ": sin cambios")
			continue
		var text = FileAccess.get_file_as_string(path)
		var ls = text.split("\n")
		for i in range(ls.size()):
			var l = ls[i]
			if l.begins_with("[ext_resource") and l.contains('type="TileSet"') and (l.contains("Tile_set_Area3_CursedLand") or l.contains("Tile_set_Area2.tres")):
				ls[i] = '[ext_resource type="TileSet" uid="' + uid_text + '" path="' + NEW_TS_PATH + '"' + l.substr(l.find(' id="'))
		text = "\n".join(ls)
		for ln in ["Floor", "Tile_Objects", "Walls"]:
			if dd.has(ln): text = patch_layer(text, ln, dd[ln])
		var fa = FileAccess.open(path, FileAccess.WRITE)
		fa.store_string(text)
		fa.close()
		res.append(n + ": " + dd["_stat"])
	return "\n".join(res)

static func has_col(layer: TileMapLayer, c: Vector2i) -> bool:
	var td = layer.get_cell_tile_data(c)
	return td != null and td.get_collision_polygons_count(0) > 0

static func sort_yx(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)

static func collect_markers(node: Node, t: Transform2D, arr: Array) -> void:
	for ch in node.get_children():
		if ch is TileMapLayer: continue
		if ch is Node2D:
			var tt: Transform2D = t * ch.transform
			arr.append([tt.origin, String(ch.name)])
			collect_markers(ch, tt, arr)

static func edge_coord(mask: int, par: int) -> Vector2i:
	var idx = (mask - 1) * 4 + par
	return Vector2i(idx % 9, 3 + idx / 9)

static func nearest_member(cm: Array, p: Vector2) -> Vector2i:
	var best = cm[0]
	var bd = 1e9
	for c in cm:
		var dd = (Vector2(c.x + 0.5, c.y + 0.5) - p).length()
		if dd < bd:
			bd = dd
			best = c
	return best

static func patch_layer(text: String, lname: String, b64: String) -> String:
	var h = text.find('[node name="' + lname + '" ')
	if h < 0: return text
	var nxt = text.find("\n[", h + 1)
	if nxt < 0: nxt = text.length()
	var sec = text.substr(h, nxt - h)
	var new_line = 'tile_map_data = PackedByteArray("' + b64 + '")'
	var i = sec.find("tile_map_data = ")
	if i >= 0:
		var e = sec.find("\n", i)
		if e < 0: e = sec.length()
		sec = sec.substr(0, i) + new_line + sec.substr(e)
	else:
		var e2 = sec.find("\n")
		sec = sec.substr(0, e2 + 1) + new_line + "\n" + sec.substr(e2 + 1)
	return text.substr(0, h) + sec + text.substr(nxt)

# Componentes 8-conexos de un diccionario de celdas.
static func components(cells: Dictionary) -> Array:
	var seen = {}
	var comps = []
	for c in cells.keys():
		if seen.has(c): continue
		var st = [c]
		var cm = []
		seen[c] = true
		while st.size() > 0:
			var p = st.pop_back()
			cm.append(p)
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					var q = p + Vector2i(dx, dy)
					if cells.has(q) and not seen.has(q):
						seen[q] = true
						st.append(q)
		comps.append(cm)
	return comps

static func conv_data(path: String, fname: String) -> Dictionary:
	var new_ts = load(NEW_TS_PATH) as TileSet
	var inst = (ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene).instantiate()
	var F = inst.get_node_or_null("Floor") as TileMapLayer
	var O = inst.get_node_or_null("Tile_Objects") as TileMapLayer
	var W = inst.get_node_or_null("Walls") as TileMapLayer
	var result = {}
	if F == null or F.tile_set == new_ts:
		inst.free()
		return result
	var markers = []
	collect_markers(inst, Transform2D.IDENTITY, markers)
	var floor_cells = {}
	var e_cells = {}
	for c in F.get_used_cells():
		var col = has_col(F, c)
		floor_cells[c] = col
		if col: e_cells[c] = true
	var obst = {}
	var decor = {}
	if O:
		for c in O.get_used_cells():
			if has_col(O, c): obst[c] = true
			else: decor[c] = true
	var walls = {}
	if W:
		for c in W.get_used_cells():
			if has_col(W, c): walls[c] = true
	# celdas con colision del piso: borde (toca el vacio) o agujero (rodeado de piso)
	var rim_cells = {}
	var hole_cells = {}
	for comp in components(e_cells):
		var is_rim = false
		for p in comp:
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					if not floor_cells.has(p + Vector2i(dx, dy)): is_rim = true
		for p in comp:
			if is_rim: rim_cells[p] = true
			else: hole_cells[p] = true
	var face_cells = {}
	for c in floor_cells:
		if not floor_cells[c]: face_cells[c] = true
	var pruned = 0
	for cm in components(face_cells):
		if cm.size() < 6:
			for p in cm: face_cells.erase(p)
			pruned += cm.size()
	# puentes: en el tileset viejo algunos pasillos seguian por celdas de pared SIN colision
	# (se caminaba por ahi aunque no hubiera piso). Se las vuelve piso para unir las islas.
	var passable = {}
	if W:
		for c in W.get_used_cells():
			if not has_col(W, c) and not floor_cells.has(c) and not obst.has(c): passable[c] = true
	var bridged = 0
	var bridge_note = ""
	var n4 = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for iter in range(8):
		var lab = {}
		var comp4 = []
		var seen4 = {}
		for c0 in face_cells.keys():
			if seen4.has(c0): continue
			var st4 = [c0]
			var cm4 = []
			seen4[c0] = true
			while st4.size() > 0:
				var p4 = st4.pop_back()
				cm4.append(p4)
				lab[p4] = comp4.size()
				for d4 in n4:
					var q4 = p4 + d4
					if face_cells.has(q4) and not seen4.has(q4):
						seen4[q4] = true
						st4.append(q4)
			comp4.append(cm4)
		if comp4.size() <= 1: break
		var best_len = 99999
		var best_cells = []
		for ci in range(comp4.size()):
			var di = {}
			var fr = []
			for p5 in comp4[ci]:
				for d5 in n4:
					var q5 = p5 + d5
					if passable.has(q5) and not di.has(q5):
						di[q5] = 1
						fr.append(q5)
			var k = 0
			while k < fr.size():
				var p6 = fr[k]
				k += 1
				for d6 in n4:
					var q6 = p6 + d6
					if passable.has(q6) and not di.has(q6):
						di[q6] = di[p6] + 1
						fr.append(q6)
			var tgt = -1
			var tl = 99999
			for p7 in di.keys():
				for d7 in n4:
					var q7 = p7 + d7
					if lab.has(q7) and lab[q7] != ci and di[p7] < tl:
						tl = di[p7]
						tgt = lab[q7]
			if tgt < 0 or tl >= best_len: continue
			var dj = {}
			var fr2 = []
			for p8 in comp4[tgt]:
				for d8 in n4:
					var q8 = p8 + d8
					if passable.has(q8) and not dj.has(q8):
						dj[q8] = 1
						fr2.append(q8)
			var k2 = 0
			while k2 < fr2.size():
				var p9 = fr2[k2]
				k2 += 1
				for d9 in n4:
					var q9 = p9 + d9
					if passable.has(q9) and not dj.has(q9):
						dj[q9] = dj[p9] + 1
						fr2.append(q9)
			var cells_on = []
			for pc in di.keys():
				if dj.has(pc) and di[pc] + dj[pc] - 1 == tl: cells_on.append(pc)
			best_len = tl
			best_cells = cells_on
		if best_cells.is_empty():
			bridge_note = " | SIN PUENTE (%d islas)" % comp4.size()
			break
		for pc2 in best_cells: face_cells[pc2] = true
		bridged += best_cells.size()
	# agujeros: bloques 2x2; los restos se agrandan a 2x2 comiendo piso vecino
	var hole_origins = []
	var hole_covered = {}
	var hole_left = {}
	var hcs = hole_cells.keys()
	hcs.sort_custom(sort_yx)
	for c in hcs:
		if hole_covered.has(c): continue
		var cs = [c, c + Vector2i(1, 0), c + Vector2i(0, 1), c + Vector2i(1, 1)]
		var ok = true
		for q in cs:
			if not hole_cells.has(q) or hole_covered.has(q): ok = false
		if ok:
			hole_origins.append(c)
			for q in cs: hole_covered[q] = true
	for c in hcs:
		if not hole_covered.has(c): hole_left[c] = true
	var left_keys = hole_left.keys()
	left_keys.sort_custom(sort_yx)
	var grown = 0
	for c in left_keys:
		if hole_covered.has(c): continue
		for o in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
			var origin = c + o
			var cs2 = [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
			var ok2 = true
			for q in cs2:
				if hole_covered.has(q) or rim_cells.has(q) or obst.has(q) or decor.has(q):
					ok2 = false
				elif not (hole_left.has(q) or face_cells.has(q)):
					ok2 = false
			if ok2:
				for q in cs2:
					hole_covered[q] = true
					face_cells.erase(q)
					hole_left.erase(q)
				hole_origins.append(origin)
				grown += 1
				break
	# obstaculos: uno o dos por cada obstaculo viejo, separados entre si
	var spheres = []
	for cm in components(obst):
		var minx = 99999
		var maxx = -99999
		var miny = 99999
		var maxy = -99999
		for p in cm:
			minx = min(minx, p.x)
			maxx = max(maxx, p.x)
			miny = min(miny, p.y)
			maxy = max(maxy, p.y)
		var w = maxx - minx + 1
		var h = maxy - miny + 1
		var ctr = Vector2((minx + maxx + 1) / 2.0, (miny + maxy + 1) / 2.0)
		if cm.size() <= 2 or (w <= 2 and h <= 2):
			spheres.append(nearest_member(cm, ctr))
		else:
			var dv = Vector2(w * 0.25, h * 0.25)
			if w >= h * 1.5: dv = Vector2(w * 0.28, 0)
			elif h >= w * 1.5: dv = Vector2(0, h * 0.28)
			var a1 = nearest_member(cm, ctr - dv)
			var a2 = nearest_member(cm, ctr + dv)
			if max(absi(a1.x - a2.x), absi(a1.y - a2.y)) < 2:
				spheres.append(nearest_member(cm, ctr))
			else:
				spheres.append(a1)
				spheres.append(a2)
	var sphere_set = {}
	for s in spheres: sphere_set[s] = true
	# banquitos 2x2 en los decorados sueltos
	var stool_origins = []
	var stool_covered = {}
	var dcs = decor.keys()
	dcs.sort_custom(sort_yx)
	for c in dcs:
		var cs3 = [c, c + Vector2i(1, 0), c + Vector2i(0, 1), c + Vector2i(1, 1)]
		var ok3 = true
		for q in cs3:
			if not decor.has(q) or stool_covered.has(q) or not face_cells.has(q): ok3 = false
		if ok3:
			stool_origins.append(c)
			for q in cs3: stool_covered[q] = true
	# agujeros nuevos en las salas generadas (5 a 14), lejos de spawns, puerta y obstaculos
	var extra_holes = 0
	var dbg = ""
	var is_gen = false
	for i in range(5, 15):
		if fname == "Level3_Room" + str(i) + ".tscn": is_gen = true
	if is_gen:
		var rng = RandomNumberGenerator.new()
		rng.seed = hash(fname)
		var want = clampi(1 + face_cells.size() / 110, 1, 4)
		var cands = []
		for margin in [[-2, 4, 3], [-1, 3, 3], [-1, 3, 2], [-1, 3, 1]]:
			cands = []
			for c in face_cells.keys():
				var ok4 = true
				for dx in range(margin[0], margin[1]):
					for dy in range(margin[0], margin[1]):
						var q = c + Vector2i(dx, dy)
						if not face_cells.has(q) or sphere_set.has(q) or obst.has(q) or stool_covered.has(q) or decor.has(q) or hole_covered.has(q):
							ok4 = false
				if not ok4: continue
				for m in markers:
					var mc = Vector2i(floori(m[0].x / 32.0), floori(m[0].y / 32.0))
					var nm: String = m[1]
					var rad = margin[2]
					if nm == "player_spawn" or nm.begins_with("Door"): rad = 5
					if max(absi(mc.x - c.x), absi(mc.y - c.y)) < rad: ok4 = false
				if ok4: cands.append(c)
			dbg += str(cands.size()) + ","
			if cands.size() > 0: break
		var chosen = []
		var tries = 0
		while chosen.size() < want and cands.size() > 0 and tries < 400:
			tries += 1
			var pick = cands[rng.randi_range(0, cands.size() - 1)]
			var far = true
			for o in chosen:
				if max(absi(o.x - pick.x), absi(o.y - pick.y)) < 8: far = false
			if far: chosen.append(pick)
		for pick in chosen:
			for q in [pick, pick + Vector2i(1, 0), pick + Vector2i(0, 1), pick + Vector2i(1, 1)]:
				hole_covered[q] = true
				face_cells.erase(q)
			hole_origins.append(pick)
			extra_holes += 1
	# lados que dan al vacio => tile de borde goteado (N=1 S=2 W=4 E=8)
	var present = {}
	for c in face_cells: present[c] = true
	for c in rim_cells: present[c] = true
	for c in hole_covered: present[c] = true
	for c in hole_left: present[c] = true
	var dirs = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
	var bits = [1, 2, 4, 8]
	var cell_info = {}
	for c in face_cells:
		var mask = 0
		for i in range(4):
			if not present.has(c + dirs[i]): mask |= bits[i]
		cell_info[c] = [mask, 0]
	for c in rim_cells:
		var mask2 = 0
		for i in range(4):
			if not present.has(c + dirs[i]): mask2 |= bits[i]
		cell_info[c] = [mask2, 1]
	F.clear()
	F.tile_set = new_ts
	if O:
		O.clear()
		O.tile_set = new_ts
	if W:
		W.clear()
		W.tile_set = new_ts
	var exposed = 0
	var corners = 0
	for c in cell_info:
		var par = posmod(c.x, 2) + 2 * posmod(c.y, 2)
		var info = cell_info[c]
		if info[0] == 0:
			# esquina interior: los dos vecinos laterales existen pero la diagonal no (NO, NE, SO, SE)
			var dbit = -1
			var diags = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]
			for k in range(4):
				var dd2 = diags[k]
				if dbit < 0 and present.has(c + Vector2i(dd2.x, 0)) and present.has(c + Vector2i(0, dd2.y)) and not present.has(c + dd2): dbit = k
			if dbit >= 0:
				var cidx = 60 + dbit * 4 + par
				F.set_cell(c, 0, Vector2i(cidx % 9, 3 + cidx / 9), info[1])
				corners += 1
			else:
				F.set_cell(c, 0, Vector2i(posmod(c.x, 2), posmod(c.y, 2)), info[1])
		else:
			F.set_cell(c, 0, edge_coord(info[0], par), 1)
			exposed += 1
	for c in hole_origins: F.set_cell(c, 0, HOLE)
	for c in hole_left: F.set_cell(c, 0, VOID)
	if O:
		for c in spheres: O.set_cell(c, 0, SPHERE)
		for c in stool_origins: O.set_cell(c, 0, STOOL)
	if W:
		for c in walls: W.set_cell(c, 0, VOID)
	result["Floor"] = Marshalls.raw_to_base64(F.tile_map_data)
	if O: result["Tile_Objects"] = Marshalls.raw_to_base64(O.tile_map_data)
	if W: result["Walls"] = Marshalls.raw_to_base64(W.tile_map_data)
	result["_stat"] = "podadas %d | agujeros %d (nuevos %d, agrandados %d, restos %d) | esferas %d->%d | bordes %d | esquinas %d | puentes %d%s | cand %s" % [pruned, hole_origins.size(), extra_holes, grown, hole_left.size(), obst.size(), spheres.size(), exposed, corners, bridged, bridge_note, dbg]
	inst.free()
	return result
