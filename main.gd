extends Node3D

var left: Joystick
var right: Joystick
var player: Player
var shop: TeaShop
var sit_btn: Button
var ui_font: Font = null

func _ready() -> void:
	# اردو فونٹ: اگر پروجیکٹ میں font.ttf رکھ دیں تو وہ استعمال ہوگا
	if ResourceLoader.exists("res://font.ttf"):
		ui_font = load("res://font.ttf")
		Human.ui_font = ui_font
	_environment()
	_ground()
	_city()
	_trees()
	shop = TeaShop.new()
	add_child(shop)
	_npcs()
	_player_and_ui()

func _mat(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _environment() -> void:
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.45, 0.6, 0.82)
	sm.sky_horizon_color = Color(0.82, 0.88, 0.94)
	sm.ground_horizon_color = Color(0.82, 0.88, 0.94)
	sm.ground_bottom_color = Color(0.8, 0.85, 0.9)
	var sky := Sky.new()
	sky.sky_material = sm
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.82, 0.88, 0.94)
	env.fog_density = 0.006
	env.glow_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -30, 0)
	sun.light_energy = 1.3
	sun.light_color = Color(1, 0.96, 0.9)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)

# ---------- بالکل برابر بڑی زمین (600 x 600) ----------
func _ground() -> void:
	var n1 := FastNoiseLite.new()
	n1.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n1.frequency = 0.01
	n1.fractal_octaves = 5
	var g := Gradient.new()
	g.set_color(0, Color(0.80, 0.87, 0.95))
	g.set_color(1, Color(1, 1, 1))
	var albedo := NoiseTexture2D.new()
	albedo.width = 1024
	albedo.height = 1024
	albedo.seamless = true
	albedo.noise = n1
	albedo.color_ramp = g
	var n2 := FastNoiseLite.new()
	n2.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n2.frequency = 0.03
	n2.fractal_octaves = 4
	var nrm := NoiseTexture2D.new()
	nrm.width = 1024
	nrm.height = 1024
	nrm.seamless = true
	nrm.noise = n2
	nrm.as_normal_map = true
	nrm.bump_strength = 6.0
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = albedo
	mat.normal_enabled = true
	mat.normal_texture = nrm
	mat.normal_scale = 0.8
	mat.roughness = 0.7
	mat.rim_enabled = true
	mat.rim = 0.3
	mat.rim_tint = 0.5
	mat.uv1_scale = Vector3(100, 100, 1)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

	var pm := PlaneMesh.new()
	pm.size = Vector2(600, 600)
	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.material_override = mat
	add_child(mi)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(600, 2, 600)
	cs.shape = bs
	cs.position.y = -1.0
	sb.add_child(cs)
	add_child(sb)

	# شہر کا چوک (صاف پتھر کی زمین)
	var pl := PlaneMesh.new()
	pl.size = Vector2(46, 46)
	var pmi := MeshInstance3D.new()
	pmi.mesh = pl
	pmi.material_override = _mat(Color(0.55, 0.57, 0.62), 0.9)
	pmi.position.y = 0.03
	add_child(pmi)

func _box(size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)

func _building(p: Vector3, w: float, d: float, h: float, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	mi.mesh = bm
	mi.material_override = _mat(col, 0.9)
	mi.position = Vector3(p.x, h / 2.0, p.z)
	add_child(mi)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = bm.size
	cs.shape = bs
	sb.add_child(cs)
	mi.add_child(sb)
	_box(Vector3(w + 0.4, 0.3, d + 0.4), Vector3(p.x, h + 0.15, p.z), _mat(Color(0.97, 0.98, 1.0), 0.9))
	var win := _mat(Color(0.15, 0.2, 0.3), 0.3)
	win.emission_enabled = true
	win.emission = Color(0.9, 0.75, 0.4)
	win.emission_energy_multiplier = 0.5
	for f in range(int(h / 3.5)):
		_box(Vector3(w * 0.85, 1.1, 0.1), Vector3(p.x, 2.2 + f * 3.5, p.z + d / 2.0 + 0.02), win)

func _city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var cols := [Color(0.82, 0.72, 0.58), Color(0.62, 0.42, 0.36), Color(0.70, 0.74, 0.78), Color(0.85, 0.80, 0.66), Color(0.55, 0.62, 0.58)]
	var spots: Array = []
	for x in range(-60, 61, 15):
		spots.append(Vector3(x + rng.randf_range(-3, 3), 0, -30 + rng.randf_range(-3, 3)))
	for x in range(-80, 81, 20):
		spots.append(Vector3(x + rng.randf_range(-3, 3), 0, -58 + rng.randf_range(-3, 3)))
	for z in range(-20, 41, 20):
		spots.append(Vector3(-70 + rng.randf_range(-3, 3), 0, z))
		spots.append(Vector3(70 + rng.randf_range(-3, 3), 0, z))
	for sp in spots:
		var p: Vector3 = sp
		_building(p, rng.randf_range(8, 13), rng.randf_range(8, 11), rng.randf_range(8, 20), cols[rng.randi() % cols.size()])

func _trees() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var bark := _mat(Color(0.3, 0.2, 0.12))
	var leaf := _mat(Color(0.2, 0.38, 0.3))
	var snowy := _mat(Color(0.9, 0.95, 0.95))
	for k in range(80):
		var a := rng.randf() * TAU
		var r := rng.randf_range(100, 270)
		var tree := Node3D.new()
		tree.position = Vector3(cos(a) * r, 0, sin(a) * r)
		tree.scale = Vector3.ONE * rng.randf_range(0.9, 1.8)
		add_child(tree)
		var trunk := MeshInstance3D.new()
		var tm := CylinderMesh.new()
		tm.top_radius = 0.2
		tm.bottom_radius = 0.28
		tm.height = 2.0
		trunk.mesh = tm
		trunk.material_override = bark
		trunk.position.y = 1.0
		tree.add_child(trunk)
		for t in range(3):
			var cone := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.0
			cm.bottom_radius = 2.0 - t * 0.55
			cm.height = 2.4
			cone.mesh = cm
			cone.material_override = snowy if t == 2 else leaf
			cone.position.y = 2.4 + t * 1.3
			tree.add_child(cone)

# ---------- گاہک (NPC) ----------
func _npcs() -> void:
	var specs := [
		{"table": 0, "front": true, "spawn": Vector3(-45, 0, 25), "delay": 0.0,
			"look": {"jacket": Color(0.2, 0.42, 0.3), "pants": Color(0.2, 0.2, 0.25), "skin": Color(0.78, 0.58, 0.44), "hair": Color(0.08, 0.06, 0.05)}},
		{"table": 0, "front": false, "spawn": Vector3(-42, 0, -14), "delay": 5.0,
			"look": {"jacket": Color(0.25, 0.3, 0.55), "pants": Color(0.3, 0.25, 0.2), "skin": Color(0.85, 0.65, 0.5), "hair": Color(0.2, 0.12, 0.06)}},
		{"table": 1, "front": true, "spawn": Vector3(45, 0, 22), "delay": 9.0,
			"look": {"jacket": Color(0.85, 0.55, 0.15), "pants": Color(0.15, 0.2, 0.3), "skin": Color(0.7, 0.5, 0.38), "hair": Color(0.05, 0.05, 0.05)}},
		{"table": 1, "front": false, "spawn": Vector3(42, 0, -16), "delay": 13.0,
			"look": {"jacket": Color(0.45, 0.45, 0.48), "pants": Color(0.12, 0.12, 0.14), "skin": Color(0.9, 0.72, 0.6), "hair": Color(0.3, 0.2, 0.1)}},
	]
	for sp in specs:
		var s: Dictionary = sp
		var ti: int = s["table"]
		var info := shop.seat_info(ti, s["front"])
		var seat: Vector3 = info["seat"]
		var face: Vector3 = info["face"]
		var tpos: Vector3 = TeaShop.TABLES[ti]
		var side := -1.0 if tpos.x < 0.0 else 1.0
		var approach := Vector3(tpos.x + side * 2.6, 0, seat.z)
		var n := NPC.new()
		add_child(n)
		n.setup(s["spawn"], [approach, seat], face, shop.serve_pos(ti), s["delay"], s["look"])
		n.seated.connect(shop.on_npc_seated)

# ---------- پلیر اور UI ----------
func _player_and_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	left = Joystick.new()
	right = Joystick.new()
	left.size = Vector2(300, 300)
	right.size = Vector2(300, 300)
	layer.add_child(left)
	layer.add_child(right)

	sit_btn = Button.new()
	sit_btn.size = Vector2(240, 96)
	sit_btn.add_theme_font_size_override("font_size", 44)
	if ui_font:
		sit_btn.add_theme_font_override("font", ui_font)
	sit_btn.visible = false
	sit_btn.pressed.connect(_on_btn)
	layer.add_child(sit_btn)

	player = Player.new()
	player.move_stick = left
	player.look_stick = right
	player.position = Vector3(0, 0.1, 26)
	add_child(player)
	player.sat_down.connect(_on_player_sat)

	get_viewport().size_changed.connect(_layout)
	_layout()

func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	left.position = Vector2(50, vs.y - 350)
	right.position = Vector2(vs.x - 350, vs.y - 350)
	sit_btn.position = Vector2(vs.x / 2.0 - 120, vs.y - 300)

func _process(_delta: float) -> void:
	if player == null:
		return
	match player.state:
		Player.State.FREE:
			var t: Vector3 = TeaShop.TABLES[2]
			sit_btn.visible = player.global_position.distance_to(t) < 3.2
			sit_btn.text = "بیٹھو"
		Player.State.SEATED:
			sit_btn.visible = true
			sit_btn.text = "اٹھو"
		_:
			sit_btn.visible = false

func _on_btn() -> void:
	if player.state == Player.State.FREE:
		var best: Dictionary = {}
		var best_d := 1e9
		for front in [true, false]:
			var info := shop.seat_info(2, front)
			var sp: Vector3 = info["seat"]
			var d := player.global_position.distance_to(sp)
			if d < best_d:
				best_d = d
				best = info
		player.sit_at(best["seat"], best["face"], best["stand"])
	elif player.state == Player.State.SEATED:
		player.stand_up()

func _on_player_sat() -> void:
	shop.on_player_sat(player)
