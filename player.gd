class_name Player
extends CharacterBody3D

signal sat_down
enum State { FREE, TO_SEAT, SEATED, STANDING }

const SPEED := 6.0
const GRAVITY := 22.0
const LIMIT := 280.0

var move_stick: Joystick
var look_stick: Joystick
var face_camera := true
var yaw := 0.0
var pitch := -0.2
var pivot: Node3D
var human: Human
var col: CollisionShape3D
var state: State = State.FREE
var seat_pos := Vector3.ZERO
var seat_face := Vector3.ZERO
var stand_pos := Vector3.ZERO
var stand_wait := 0.0

func _ready() -> void:
	col = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)
	human = Human.new()
	add_child(human)
	human.build({})
	_build_camera()
	_build_snow()

func sit_at(seat: Vector3, face: Vector3, stand: Vector3) -> void:
	seat_pos = seat
	seat_face = face
	stand_pos = stand
	velocity = Vector3.ZERO
	col.set_deferred("disabled", true)
	state = State.TO_SEAT

func stand_up() -> void:
	human.sitting = false
	human.set_cup(false)
	stand_wait = 0.7
	state = State.STANDING

# ---------- camera ----------
func _build_camera() -> void:
	pivot = Node3D.new()
	pivot.top_level = true
	add_child(pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 4.5
	arm.margin = 0.3
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	var cam := Camera3D.new()
	cam.fov = 70
	cam.far = 500
	arm.add_child(cam)

# ---------- snowfall ----------
func _build_snow() -> void:
	var p := GPUParticles3D.new()
	p.amount = 2500
	p.lifetime = 7.0
	p.position = Vector3(0, 9, 0)
	p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-20, -14, -20), Vector3(40, 28, 40))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(18, 0.5, 18)
	pm.direction = Vector3(0, -1, 0)
	pm.spread = 8.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.5
	pm.gravity = Vector3(0.4, -1.2, 0.0)
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.07)
	var qm := StandardMaterial3D.new()
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.albedo_color = Color(1, 1, 1, 0.9)
	q.material = qm
	p.draw_pass_1 = q
	add_child(p)

# ---------- main loop ----------
func _physics_process(delta: float) -> void:
	var look := look_stick.value if look_stick else Vector2.ZERO
	yaw -= look.x * 2.6 * delta
	pitch = clampf(pitch - look.y * 1.8 * delta, -1.1, 0.4)
	pivot.rotation = Vector3(pitch, yaw, 0)

	match state:
		State.FREE:
			_free_move(delta)
		State.TO_SEAT:
			_to_seat(delta)
		State.SEATED:
			var f := seat_face - global_position
			human.rotation.y = lerp_angle(human.rotation.y, atan2(-f.x, -f.z), 6.0 * delta)
			human.animate(delta, 0.0)
		State.STANDING:
			_standing(delta)

	pivot.global_position = global_position + Vector3(0, 1.5 - 0.4 * human.sit_blend, 0)

func _free_move(delta: float) -> void:
	var m := move_stick.value if move_stick else Vector2.ZERO
	m += Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	m = m.limit_length(1.0)
	var moving := m.length() > 0.1
	var dir := Basis(Vector3.UP, yaw) * Vector3(m.x, 0, m.y)

	velocity.x = lerpf(velocity.x, dir.x * SPEED, 12.0 * delta)
	velocity.z = lerpf(velocity.z, dir.z * SPEED, 12.0 * delta)
	if is_on_floor():
		velocity.y = -1.0
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()
	position.x = clampf(position.x, -LIMIT, LIMIT)
	position.z = clampf(position.z, -LIMIT, LIMIT)

	# رکا ہو تو پلیر اپنی جگہ اور اپنے رخ پر کھڑا رہتا ہے
	if moving:
		var target := yaw
		if not face_camera:
			target = atan2(-dir.x, -dir.z)
		human.rotation.y = lerp_angle(human.rotation.y, target, 10.0 * delta)
	human.animate(delta, Vector2(velocity.x, velocity.z).length())

func _to_seat(delta: float) -> void:
	var d := seat_pos - global_position
	d.y = 0.0
	if d.length() < 0.06:
		global_position = Vector3(seat_pos.x, global_position.y, seat_pos.z)
		human.sitting = true
		state = State.SEATED
		sat_down.emit()
		return
	global_position += d.normalized() * minf(d.length(), 2.2 * delta)
	human.rotation.y = lerp_angle(human.rotation.y, atan2(-d.x, -d.z), 10.0 * delta)
	human.animate(delta, 2.2)

func _standing(delta: float) -> void:
	stand_wait -= delta
	if stand_wait > 0.0:
		human.animate(delta, 0.0)
		return
	var d := stand_pos - global_position
	d.y = 0.0
	if d.length() < 0.08:
		col.set_deferred("disabled", false)
		state = State.FREE
		return
	global_position += d.normalized() * minf(d.length(), 1.8 * delta)
	human.rotation.y = lerp_angle(human.rotation.y, atan2(-d.x, -d.z), 8.0 * delta)
	human.animate(delta, 1.8)
