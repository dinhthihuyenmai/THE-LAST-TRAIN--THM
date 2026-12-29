class_name StationView
extends CanvasLayer
## Cảnh dừng ở nhà ga, dùng ảnh nền của chủ dự án (1344x756).
## Ba lớp phóng to khác nhau để tạo chiều sâu: sân ga, nhân vật, khung cửa toa tàu.

const SIZE := Vector2(1344, 756)
const FEET_Y := 592.0
var root := Control.new()
var back := Node2D.new()
var actors := Node2D.new()
var front := Node2D.new()
var door := Node2D.new()
var close := 0.0       # 0: thấy cả người, 1: khung cận khi nói chuyện
var target := 0.0
var look := Vector2(655, 330)
var shake := 0.0

func _ready() -> void:
	layer = 0
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	back.add_child(_picture("res://assets/scenery/station_rain.png"))
	back.add_child(_rain_sheet(0.22))
	front.add_child(door)
	_build_door()
	var frame := _picture("res://assets/scenery/train_frame.png")
	frame.material = ShaderMaterial.new()
	frame.material.shader = load("res://assets/shaders/wide.gdshader")
	extend_sides(frame)
	front.add_child(frame)
	for n in [back, actors, front]:
		root.add_child(n)
	visible = false

## Tỉ lệ để thấy trọn chiều cao ảnh; màn hình quá rộng thì mới cắt bớt trên dưới
static func fit(view: Vector2) -> float:
	return maxf(view.y / SIZE.y, view.x / (SIZE.x * 1.4))

## Cho ảnh dài thêm hai bên, shader lo phần soi gương
static func extend_sides(s: Sprite2D) -> void:
	var t := s.texture.get_size()
	s.region_enabled = true
	s.region_rect = Rect2(-t.x * 0.25, 0, t.x * 1.5, t.y)
	s.offset = Vector2(-t.x * 0.25, 0)

func _picture(path: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.centered = false
	s.scale = SIZE / s.texture.get_size()
	s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return s

func _rain_sheet(k: float) -> ColorRect:
	var r := ColorRect.new()
	r.size = Vector2(708, 664)
	r.position = Vector2(308, 92)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/rain.gdshader")
	m.set_shader_parameter("strength", k)
	r.material = m
	return r

func _bar(x: float, y: float, w: float, h: float, c: Color) -> void:
	var r := ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	door.add_child(r)

## Cửa kính trượt: đóng khi quan sát, trượt sang trái khi mở
func _build_door() -> void:
	_bar(308, 92, 708, 664, Color(0.5, 0.58, 0.85, 0.06))
	var dark := Color("17131c")
	_bar(304, 92, 16, 664, dark)
	_bar(1004, 92, 16, 664, dark)
	_bar(304, 92, 716, 10, dark)
	_bar(304, 742, 716, 14, dark)
	_bar(988, 400, 6, 90, Color("b98a3e"))
	for x in [380.0, 440.0]:
		var p := Polygon2D.new()
		p.polygon = PackedVector2Array([Vector2(x + 150, 102), Vector2(x + 182, 102), Vector2(x - 8, 742), Vector2(x - 40, 742)])
		p.color = Color(0.8, 0.86, 1.0, 0.035)
		door.add_child(p)

func move_door(open: bool) -> void:
	var t := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(door, "position:x", -730.0 if open else 0.0, 0.8)
	await t.finished

func reset() -> void:
	door.position.x = 0
	close = 0.0
	target = 0.0
	shake = 0.0

## Vị trí của một điểm trên người nhân vật trên màn hình
func screen_point(g: Girl) -> Vector2:
	return actors.position + (g.position - Vector2(0, g.height * 0.75)) * actors.scale

func focus_on(g: Girl) -> void:
	look = Vector2(g.position.x, FEET_Y - g.height)

func _process(delta: float) -> void:
	if not visible:
		return
	close = lerpf(close, target, 1.0 - exp(-delta * 4.0))
	var k := smoothstep(0.0, 1.0, close)
	var view := root.size
	var base := fit(view)
	var cover := maxf(view.x / SIZE.x, view.y / SIZE.y)
	var mid := view * 0.5
	if shake > 0.0:
		mid += Vector2(randf_range(-14, 14), randf_range(-14, 14)) * shake
	# Khung rộng: đẩy cảnh lên trên màn hình dẹt để khung thoại không che bàn chân
	var spare := maxf(0.0, (SIZE.y * base - view.y) * 0.5)
	var lift := clampf(mid.y + (FEET_Y - 378.0) * base - (view.y - 152.0), 0.0, spare) / base
	var wide := Vector2(672, 378 + lift)
	# Sân ga: không phóng nhỏ hơn 2 lần khi cận để khung cửa vẽ sẵn không lọt vào
	var zb := lerpf(1.0, 2.05, k)
	var bc := wide.lerp(Vector2(clampf(look.x, 645, 678), 318), k)
	_place(back, lerpf(base, cover, k) * zb, bc, mid)
	_place(front, lerpf(base, cover, k) * lerpf(1.0, 2.6, k), wide.lerp(Vector2(662, 330), k), mid)
	# Nhân vật: cận từ đỉnh đầu tới khoảng giữa đùi, lệch trái để chừa chỗ cho nút bấm
	var za := base * lerpf(1.0, 2.35, k)
	var from := mid - wide * base
	var to := Vector2(view.x * 0.43, view.y * 0.07) - look * za
	actors.scale = Vector2(za, za)
	actors.position = from.lerp(to + (mid - view * 0.5), k)
	if k < 1.0 and view.x / SIZE.x < view.y / SIZE.y:
		# Màn hình dọc: giữ nhân vật đang chọn ở giữa
		actors.position.x = lerpf(from.x, to.x, k)

func _place(n: Node2D, s: float, c: Vector2, mid: Vector2) -> void:
	n.scale = Vector2(s, s)
	n.position = mid - c * s
