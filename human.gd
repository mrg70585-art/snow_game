class_name Human
extends Node3D

static var ui_font: Font = null
const HIP := 0.95

var torso: Node3D
var arm_l: Node3D
var arm_r: Node3D
var elbow_l: Node3D
var elbow_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var knee_l: Node3D
var knee_r: Node3D
var cup: Node3D
var bubble: Label3D
var bubble_time := 0.0
var walk_t := 0.0
var sip_t := 0.0
var sit_blend := 0.0
var sitting := false
var _unit: SphereMesh

# ---------- آواز (TTS) ----------
static func speak(ur: String, roman: String) -> void:
	var vs := DisplayServer.tts_get_voices_for_language("ur")
	if vs.size() > 0:
		DisplayServer.tts_speak(ur, vs[0])
		return
	var all := DisplayServer.tts_get_voices()
	var pick := ""
	for v in all:
		var dd: Dictionary = v
		if str(dd.get("language", "")).begins_with("en"):
			pick = str(dd.get("id", ""))
			break
	if pick == "" and all.size() > 0:
		var d0: Dictionary = all[0]
		pick = str(d0.get("id", ""))
	if pick != "":
		DisplayServer.tts_speak(roman, pick)

# ---------- helpers ----------
func _mat(c: Color, rough := 0.7) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m

func _capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 16
	c.rings = 6
	return c

func _cyl(rt: float, rb: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = rt
	c.bottom_radius = rb
	c.height = h
	c.radial_segments = 20
	c.rings = 1
	return c

func _torus(ri: float, ro: float) -> TorusMesh:
	var t := TorusMesh.new()
	t.inner_radius = ri
	t.outer_radius = ro
	return t

func _t(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y - HIP, z)

func _add(parent: Node3D, mesh: Mesh, mat: Material, pos := Vector3.ZERO, scl := Vector3.ONE, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	m.position = pos
	m.scale = scl
	m.rotation = rot
	parent.add_child(m)
	return m

func _ell(parent: Node3D, mat: Material, pos: Vector3, size: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	return _add(parent, _unit, mat, pos, size, rot)

func _node(parent: Node3D, pos: Vector3, rot := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	n.rotation = rot
	parent.add_child(n)
	return n

# ---------- انسان بنانا ----------
# o: skin, jacket, pants, hair (Color)، apron, cap (bool)
func build(o: Dictionary = {}) -> void:
	_unit = SphereMesh.new()
	_unit.radius = 0.5
	_unit.height = 1.0
	_unit.radial_segments = 32
	_unit.rings = 16

	var skin := _mat(o.get("skin", Color(0.89, 0.70, 0.58)), 0.5)
	var jacket := _mat(o.get("jacket", Color(0.68, 0.10, 0.12)), 0.75)
	var cuff := _mat(Color(0.2, 0.2, 0.2), 0.8)
	var pants := _mat(o.get("pants", Color(0.16, 0.21, 0.34)), 0.9)
	var boots := _mat(Color(0.27, 0.16, 0.09), 0.6)
	var sole := _mat(Color(0.05, 0.05, 0.05), 0.8)
	var white := _mat(Color(0.96, 0.96, 0.95), 0.25)
	var iris := _mat(Color(0.28, 0.16, 0.08), 0.2)
	var dark := _mat(Color(0.02, 0.02, 0.02), 0.2)
	var lips := _mat(Color(0.68, 0.34, 0.33), 0.4)
	var hair := _mat(o.get("hair", Color(0.10, 0.07, 0.05)), 0.6)
	var scarf := _mat(Color(0.93, 0.93, 0.90), 0.95)

	torso = _node(self, Vector3(0, HIP, 0))
	_ell(self, pants, Vector3(0, 0.93, 0), Vector3(0.33, 0.22, 0.21))
	_ell(torso, jacket, _t(0, 1.12, 0), Vector3(0.34, 0.30, 0.23))
	_ell(torso, jacket, _t(0, 1.34, 0), Vector3(0.38, 0.32, 0.23))
	_add(torso, _cyl(0.046, 0.05, 0.13), skin, _t(0, 1.50, 0.005))
	if not o.get("apron", false):
		_add(torso, _torus(0.05, 0.105), scarf, _t(0, 1.485, 0), Vector3(1, 1.2, 1))
	else:
		_ell(torso, white, _t(0, 1.14, -0.085), Vector3(0.31, 0.52, 0.1))

	# سر
	var head := _node(torso, _t(0, 1.55, 0))
	_ell(head, skin, Vector3(0, 0.11, 0), Vector3(0.155, 0.23, 0.19))
	_ell(head, skin, Vector3(0, 0.03, -0.035), Vector3(0.12, 0.11, 0.13))
	_ell(head, skin, Vector3(0, -0.005, -0.085), Vector3(0.05, 0.04, 0.04))
	_ell(head, hair, Vector3(0, 0.17, 0.012), Vector3(0.165, 0.20, 0.205))
	_ell(head, hair, Vector3(0, 0.10, 0.02), Vector3(0.15, 0.15, 0.17))
	if o.get("cap", false):
		_ell(head, white, Vector3(0, 0.19, 0.005), Vector3(0.17, 0.12, 0.2))
	for s in [-1.0, 1.0]:
		_ell(head, skin, Vector3(s * 0.0775, 0.095, 0.005), Vector3(0.014, 0.045, 0.03))
		_ell(head, skin, Vector3(s * 0.045, 0.065, -0.075), Vector3(0.05, 0.045, 0.04))
		_ell(head, white, Vector3(s * 0.034, 0.115, -0.083), Vector3(0.026, 0.017, 0.014))
		_ell(head, iris, Vector3(s * 0.034, 0.115, -0.0895), Vector3(0.013, 0.013, 0.006))
		_ell(head, dark, Vector3(s * 0.034, 0.115, -0.0925), Vector3(0.007, 0.007, 0.004))
		_ell(head, skin, Vector3(s * 0.034, 0.1265, -0.082), Vector3(0.03, 0.01, 0.018))
		_ell(head, hair, Vector3(s * 0.034, 0.139, -0.0825), Vector3(0.038, 0.008, 0.012), Vector3(0, 0, s * 0.12))
		_ell(head, skin, Vector3(s * 0.013, 0.068, -0.1), Vector3(0.014, 0.016, 0.018))
	_ell(head, skin, Vector3(0, 0.095, -0.1), Vector3(0.02, 0.05, 0.03))
	_ell(head, skin, Vector3(0, 0.072, -0.107), Vector3(0.024, 0.022, 0.024))
	_ell(head, lips, Vector3(0, 0.041, -0.097), Vector3(0.04, 0.008, 0.012))
	_ell(head, lips, Vector3(0, 0.028, -0.097), Vector3(0.036, 0.009, 0.013))

	# بات کا بلبلہ
	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.no_depth_test = true
	bubble.font_size = 72
	bubble.pixel_size = 0.004
	bubble.outline_size = 16
	bubble.modulate = Color(1, 1, 1)
	bubble.outline_modulate = Color(0, 0, 0)
	bubble.position = Vector3(0, 2.15, 0)
	bubble.visible = false
	if ui_font:
		bubble.font = ui_font
	add_child(bubble)

	# بازو، ہاتھ، ٹانگیں
	for s in [-1.0, 1.0]:
		_ell(torso, jacket, _t(s * 0.2, 1.45, 0), Vector3(0.115, 0.115, 0.115))
		var arm := _node(torso, _t(s * 0.205, 1.45, 0))
		_add(arm, _cyl(0.05, 0.042, 0.29), jacket, Vector3(0, -0.145, 0))
		var elbow := _node(arm, Vector3(0, -0.29, 0))
		_ell(elbow, jacket, Vector3.ZERO, Vector3(0.088, 0.088, 0.088))
		_add(elbow, _cyl(0.042, 0.036, 0.19), jacket, Vector3(0, -0.095, 0))
		_add(elbow, _torus(0.034, 0.05), cuff, Vector3(0, -0.185, 0))
		_add(elbow, _cyl(0.031, 0.027, 0.09), skin, Vector3(0, -0.225, 0))
		var hand := _node(elbow, Vector3(0, -0.27, 0), Vector3(0.12, 0, 0))
		_build_hand(hand, s, skin)
		if s < 0:
			arm_l = arm
			elbow_l = elbow
		else:
			arm_r = arm
			elbow_r = elbow
			_make_cup(hand)

		var leg := _node(self, Vector3(s * 0.095, 0.93, 0))
		_add(leg, _cyl(0.088, 0.062, 0.43), pants, Vector3(0, -0.215, 0))
		var knee := _node(leg, Vector3(0, -0.43, 0))
		_ell(knee, pants, Vector3.ZERO, Vector3(0.124, 0.124, 0.124))
		_add(knee, _cyl(0.06, 0.045, 0.42), pants, Vector3(0, -0.21, 0))
		_add(knee, _cyl(0.062, 0.06, 0.22), boots, Vector3(0, -0.31, 0))
		_ell(knee, boots, Vector3(0, -0.455, -0.055), Vector3(0.1, 0.085, 0.28))
		_ell(knee, boots, Vector3(0, -0.42, 0.0), Vector3(0.1, 0.1, 0.1))
		_add(knee, BoxMesh.new(), sole, Vector3(0, -0.492, -0.05), Vector3(0.1, 0.016, 0.27))
		if s < 0:
			leg_l = leg
			knee_l = knee
		else:
			leg_r = leg
			knee_r = knee

func _build_hand(hand: Node3D, s: float, skin: Material) -> void:
	_ell(hand, skin, Vector3(0, -0.045, 0), Vector3(0.032, 0.095, 0.082))
	var lens := [0.068, 0.078, 0.072, 0.058]
	var zs := [-0.027, -0.009, 0.009, 0.027]
	for i in range(4):
		var f := _node(hand, Vector3(0, -0.085, zs[i]), Vector3(0, 0, -s * 0.28))
		_add(f, _capsule(0.0085, lens[i]), skin, Vector3(0, -lens[i] / 2.0, 0))
	var th := _node(hand, Vector3(-s * 0.012, -0.04, -0.04), Vector3(0.35, 0, 0))
	_add(th, _capsule(0.0105, 0.06), skin, Vector3(0, -0.03, 0))

func _make_cup(hand: Node3D) -> void:
	cup = _node(hand, Vector3(0, -0.1, -0.04))
	_add(cup, _cyl(0.034, 0.024, 0.06), _mat(Color(0.95, 0.95, 0.93), 0.3))
	_add(cup, _cyl(0.03, 0.03, 0.004), _mat(Color(0.5, 0.28, 0.12), 0.3), Vector3(0, 0.028, 0))
	cup.visible = false

func set_cup(on: bool) -> void:
	cup.visible = on
	sip_t = 0.0

func say(text: String, dur := 3.0) -> void:
	bubble.text = text
	bubble.visible = true
	bubble_time = dur

# ---------- اینیمیشن ----------
func animate(delta: float, spd: float) -> void:
	sit_blend = move_toward(sit_blend, 1.0 if sitting else 0.0, delta * 2.5)
	walk_t += delta * spd * 1.5
	var amp := clampf(spd / 2.5, 0.0, 1.0)
	var s := sin(walk_t)
	var c := cos(walk_t)
	var sip := 0.0
	if cup and cup.visible and sit_blend > 0.9:
		sip_t += delta
		var ph := fmod(sip_t, 7.0)
		if ph < 2.4:
			sip = sin(ph / 2.4 * PI)
	var b := sit_blend
	leg_l.rotation.x = lerpf(s * 0.75 * amp, 1.45, b)
	leg_r.rotation.x = lerpf(-s * 0.75 * amp, 1.45, b)
	knee_l.rotation.x = lerpf(-maxf(0.0, c) * 0.95 * amp, -1.5, b)
	knee_r.rotation.x = lerpf(-maxf(0.0, -c) * 0.95 * amp, -1.5, b)
	arm_l.rotation.x = lerpf(-s * 0.65 * amp, 0.7, b)
	arm_r.rotation.x = lerpf(s * 0.65 * amp, 0.7 - sip * 0.15, b)
	elbow_l.rotation.x = lerpf(0.12 + maxf(0.0, -s) * 0.6 * amp, 0.9, b)
	elbow_r.rotation.x = lerpf(0.12 + maxf(0.0, s) * 0.6 * amp, 0.9 + sip * 1.3, b)
	torso.rotation.y = lerpf(-s * 0.10 * amp, 0.0, b)
	torso.rotation.x = lerpf(-0.06 * amp, 0.0, b)
	position.y = lerpf((cos(walk_t * 2.0) * 0.5 + 0.5) * 0.03 * amp, -0.40, b)
	if bubble_time > 0.0:
		bubble_time -= delta
		if bubble_time <= 0.0:
			bubble.visible = false
