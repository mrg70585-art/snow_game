class_name NPC
extends Node3D

signal seated(npc: NPC)

var human: Human
var path: Array = []
var idx := 0
var speed := 1.5
var state := 0   # 0 انتظار، 1 چل رہا ہے، 2 بیٹھ گیا
var delay := 0.0
var face_pos := Vector3.ZERO
var serve_pos := Vector3.ZERO

func setup(spawn: Vector3, p: Array, face: Vector3, serve: Vector3, wait: float, look: Dictionary) -> void:
	position = spawn
	path = p
	face_pos = face
	serve_pos = serve
	delay = wait
	human = Human.new()
	add_child(human)
	human.build(look)
	var first: Vector3 = path[0]
	var d := first - spawn
	human.rotation.y = atan2(-d.x, -d.z)
	visible = false

func _process(delta: float) -> void:
	match state:
		0:
			delay -= delta
			if delay <= 0.0:
				state = 1
				visible = true
		1:
			var target: Vector3 = path[idx]
			var d := target - position
			d.y = 0.0
			if d.length() < 0.05:
				idx += 1
				if idx >= path.size():
					state = 2
					human.sitting = true
					seated.emit(self)
				return
			position += d.normalized() * minf(d.length(), speed * delta)
			human.rotation.y = lerp_angle(human.rotation.y, atan2(-d.x, -d.z), 6.0 * delta)
			human.animate(delta, speed)
		2:
			var f := face_pos - position
			human.rotation.y = lerp_angle(human.rotation.y, atan2(-f.x, -f.z), 6.0 * delta)
			human.animate(delta, 0.0)
