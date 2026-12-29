class_name Slash
extends Node2D
## Vệt chém hình lưỡi liềm, vẽ dần từ from tới to.

var from := Vector2.ZERO
var to := Vector2.ZERO
var bend := 60.0   # độ cong
var width := 30.0
var head := 0.0
var tail := 0.0

func _draw() -> void:
	_blade(width * 2.6, Color(0.9, 0.02, 0.08, 0.22))
	_blade(width * 1.5, Color(1.0, 0.08, 0.12, 0.6))
	_blade(width * 0.55, Color(1.0, 0.9, 0.86, 1.0))

func _blade(w: float, c: Color) -> void:
	if head - tail < 0.02:
		return
	var side := (to - from).orthogonal().normalized()
	var a := PackedVector2Array()
	var b := PackedVector2Array()
	for i in 25:
		var u := lerpf(tail, head, i / 24.0)
		var p := from.lerp(to, u) + side * bend * 4.0 * u * (1.0 - u)
		var h := w * 0.5 * maxf(sin(PI * i / 24.0), 0.01)
		a.append(p + side * h)
		b.append(p - side * h)
	b.reverse()
	a.append_array(b)
	draw_colored_polygon(a, c)

func play(time: float, vanish := true) -> void:
	var t := create_tween()
	t.tween_method(func(v: float):
		head = v
		queue_redraw(), 0.0, 1.0, time)
	if vanish:
		t.tween_method(func(v: float):
			tail = v
			queue_redraw(), 0.0, 1.0, time * 2.0)
		t.tween_callback(queue_free)
