class_name Joystick
extends Control

@export var radius := 110.0
var value := Vector2.ZERO
var knob := Vector2.ZERO
var finger := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and get_global_rect().has_point(event.position):
			finger = event.index
			_update(event.position)
		elif not event.pressed and event.index == finger:
			finger = -1
			value = Vector2.ZERO
			knob = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag and event.index == finger:
		_update(event.position)

func _update(pos: Vector2) -> void:
	var d := pos - get_global_rect().get_center()
	if d.length() > radius:
		d = d.normalized() * radius
	knob = d
	value = d / radius
	queue_redraw()

func _draw() -> void:
	var c := size / 2.0
	draw_circle(c, radius, Color(1, 1, 1, 0.12))
	draw_arc(c, radius, 0, TAU, 48, Color(1, 1, 1, 0.5), 3.0)
	draw_circle(c + knob, radius * 0.4, Color(1, 1, 1, 0.55))
