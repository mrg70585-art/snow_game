class_name TeaShop
extends Node3D

const TABLES := [Vector3(-6, 0, 3), Vector3(6, 0, 3), Vector3(0, 0, 9)]
const HOME := Vector3(0, 0, -6.0)
const STOVE := Vector3(-2.0, 0, -6.4)
const EXIT_IN := Vector3(3.95, 0, -6.0)
const EXIT_OUT := Vector3(3.95, 0, -2.4)
const KEEPER_SPEED := 2.2

var keeper: Human
var orders: Array = []
var steps: Array = []

# ---------- helpers ----------
func _m(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _box(size: Vector3, pos: Vector3, mat: Material, collide := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		sb.add_child(cs)
		mi.add_child(sb)
	return mi

func _cyl(rt: float, rb: float, h: float, pos: Vector3, mat: Material, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	add_child(mi)
	return mi

func seat_info(table: int, front: bool) -> Dictionary:
	var t: Vector3 = TABLES[table]
	var sz := 1.1 if front else -1.1
	var out := 1.4 if front else -1.4
	return {"seat": Vector3(t.x, 0, t.z + sz), "face": t, "stand": Vector3(t.x, 0, t.z + sz + out)}

func serve_pos(table: int) -> Vector3:
	var t: Vector3 = TABLES[table]
	var side := 1.5 if t.x <= 0.0 else -1.5
	return Vector3(t.x + side, 0, t.z)

# ---------- دکان بنانا ----------
func _ready() -> void:
	var teal := _m(Color(0.12, 0.52, 0.52))
	var wood := _m(Color(0.45, 0.28, 0.15))
	var wood2 := _m(Color(0.62, 0.42, 0.24))
	var roof := _m(Color(0.55, 0.15, 0.12))
	var snow := _m(Color(0.96, 0.97, 1.0), 0.9)
	var dark := _m(Color(0.12, 0.12, 0.13))
	var steel := _m(Color(0.78, 0.78, 0.82), 0.3)
	steel.metallic = 0.8
	var white := _m(Color(0.95, 0.95, 0.93), 0.3)

	# دیواریں، چھت
	_box(Vector3(10.2, 3.2, 0.3), Vector3(0, 1.6, -9.15), teal)
	_box(Vector3(0.3, 3.2, 6.3), Vector3(-4.95, 1.6, -6.0), teal)
	_box(Vector3(0.3, 3.2, 6.3), Vector3(4.95, 1.6, -6.0), teal)
	_box(Vector3(10.8, 0.25, 7.8), Vector3(0, 3.3, -5.5), roof, false)
	_box(Vector3(10.8, 0.15, 7.8), Vector3(0, 3.5, -5.5), snow, false)

	# کاؤنٹر
	_box(Vector3(6.4, 1.0, 0.7), Vector3(0, 0.5, -4.6), wood)
	_box(Vector3(6.7, 0.06, 0.95), Vector3(0, 1.03, -4.6), wood2, false)
	for i in range(6):
		_cyl(0.04, 0.028, 0.07, Vector3(-2.5 + i * 1.0, 1.11, -4.55), white)

	# شیلف اور مرتبان
	_box(Vector3(7.0, 0.08, 0.45), Vector3(0, 1.9, -8.85), wood, false)
	var jar_cols := [Color(0.8, 0.15, 0.1), Color(0.9, 0.75, 0.1), Color(0.2, 0.6, 0.3)]
	for i in range(9):
		_cyl(0.1, 0.1, 0.25, Vector3(-3.0 + i * 0.75, 2.07, -8.85), _m(jar_cols[i % 3], 0.4))

	# چولہا اور کیتلی
	_box(Vector3(1.2, 0.85, 0.8), Vector3(-2.0, 0.425, -7.6), dark)
	_cyl(0.2, 0.24, 0.32, Vector3(-2.0, 1.01, -7.6), steel)
	var lid := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.1
	sm.height = 0.14
	lid.mesh = sm
	lid.material_override = steel
	lid.position = Vector3(-2.0, 1.2, -7.6)
	add_child(lid)
	_cyl(0.025, 0.04, 0.3, Vector3(-1.75, 1.12, -7.6), steel, Vector3(0, 0, -0.9))

	# روشنی
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.8, -6.0)
	lamp.omni_range = 10.0
	lamp.light_energy = 2.0
	lamp.light_color = Color(1.0, 0.8, 0.5)
	add_child(lamp)

	# بورڈ
	_box(Vector3(6.0, 1.3, 0.1), Vector3(0, 2.7, -1.5), _m(Color(0.45, 0.08, 0.08)), false)
	var sign := Label3D.new()
	sign.text = "چائے خانہ\nCHAI KHANA"
	sign.font_size = 80
	sign.pixel_size = 0.007
	sign.outline_size = 10
	sign.modulate = Color(1.0, 0.9, 0.4)
	sign.position = Vector3(0, 2.7, -1.43)
	if Human.ui_font:
		sign.font = Human.ui_font
	add_child(sign)

	_build_furniture()

	# دکاندار
	keeper = Human.new()
	add_child(keeper)
	keeper.build({"jacket": Color(0.93, 0.92, 0.88), "pants": Color(0.15, 0.15, 0.17),
		"hair": Color(0.12, 0.1, 0.08), "skin": Color(0.78, 0.58, 0.44), "apron": true, "cap": true})
	keeper.position = HOME
	keeper.rotation.y = PI

func _build_furniture() -> void:
	var top := _m(Color(0.2, 0.5, 0.3))
	var metal := _m(Color(0.3, 0.3, 0.32), 0.5)
	var stool := _m(Color(0.8, 0.1, 0.1), 0.5)
	for i in range(TABLES.size()):
		var t: Vector3 = TABLES[i]
		_cyl(0.65, 0.65, 0.05, t + Vector3(0, 0.72, 0), top)
		_cyl(0.06, 0.06, 0.7, t + Vector3(0, 0.35, 0), metal)
		_cyl(0.3, 0.3, 0.03, t + Vector3(0, 0.015, 0), metal)
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = 0.65
		sh.height = 0.8
		cs.shape = sh
		cs.position.y = 0.4
		sb.position = t
		sb.add_child(cs)
		add_child(sb)
		for front in [true, false]:
			var info := seat_info(i, front)
			var sp: Vector3 = info["seat"]
			_cyl(0.22, 0.22, 0.07, sp + Vector3(0, 0.45, 0), stool)
			_cyl(0.04, 0.04, 0.42, sp + Vector3(0, 0.21, 0), metal)
			_cyl(0.17, 0.17, 0.03, sp + Vector3(0, 0.015, 0), metal)

# ---------- آرڈر اور سروس ----------
func on_npc_seated(npc: NPC) -> void:
	npc.human.say("ایک چائے!", 2.0)
	get_tree().create_timer(1.8).timeout.connect(_queue.bind(npc, npc.serve_pos, ""))

func on_player_sat(p: Player) -> void:
	if p.human.cup.visible:
		return
	p.human.say("میرے لیے بھی چائے لاؤ!", 3.5)
	Human.speak("میرے لیے بھی چائے لاؤ!", "Mere liye bhi chai lao!")
	get_tree().create_timer(2.5).timeout.connect(_queue.bind(p, serve_pos(2), "ابھی لاتا ہوں!"))

func _queue(who: Node3D, serve: Vector3, reply: String) -> void:
	if reply != "":
		keeper.say(reply, 2.5)
	orders.append({"who": who, "serve": serve})

func _plan(o: Dictionary) -> void:
	var who: Node3D = o["who"]
	var serve: Vector3 = o["serve"]
	steps = [
		{"t": "go", "p": STOVE},
		{"t": "wait", "s": 2.0},
		{"t": "cup", "on": true},
		{"t": "go", "p": EXIT_IN},
		{"t": "go", "p": EXIT_OUT},
		{"t": "go", "p": serve},
		{"t": "turn", "p": who.global_position, "n": 0.0},
		{"t": "deliver", "who": who},
		{"t": "wait", "s": 0.8},
		{"t": "cup", "on": false},
		{"t": "go", "p": EXIT_OUT},
		{"t": "go", "p": EXIT_IN},
		{"t": "go", "p": HOME},
		{"t": "front"},
	]

func _deliver(who: Node3D) -> void:
	if who is Player and who.state != Player.State.SEATED:
		return
	var h: Human = who.human
	h.set_cup(true)
	h.say("شکریہ!", 2.0)

func _process(delta: float) -> void:
	var spd := 0.0
	if steps.is_empty() and not orders.is_empty():
		_plan(orders.pop_front())
	if not steps.is_empty():
		var st: Dictionary = steps[0]
		match st["t"]:
			"go":
				var p: Vector3 = st["p"]
				var d := p - keeper.position
				d.y = 0.0
				if d.length() < 0.08:
					steps.pop_front()
				else:
					keeper.position += d.normalized() * minf(d.length(), KEEPER_SPEED * delta)
					keeper.rotation.y = lerp_angle(keeper.rotation.y, atan2(-d.x, -d.z), 8.0 * delta)
					spd = KEEPER_SPEED
			"wait":
				st["s"] = float(st["s"]) - delta
				if float(st["s"]) <= 0.0:
					steps.pop_front()
			"cup":
				keeper.set_cup(st["on"])
				steps.pop_front()
			"turn":
				var p2: Vector3 = st["p"]
				var d2 := p2 - keeper.position
				keeper.rotation.y = lerp_angle(keeper.rotation.y, atan2(-d2.x, -d2.z), 8.0 * delta)
				st["n"] = float(st["n"]) + delta
				if float(st["n"]) > 0.5:
					steps.pop_front()
			"deliver":
				_deliver(st["who"])
				steps.pop_front()
			"front":
				keeper.rotation.y = lerp_angle(keeper.rotation.y, PI, 8.0 * delta)
				if absf(angle_difference(keeper.rotation.y, PI)) < 0.05:
					steps.pop_front()
	keeper.animate(delta, spd)
