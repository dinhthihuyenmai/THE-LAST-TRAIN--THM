class_name RideView
extends CanvasLayer
## Tàu chạy: nhìn dọc toa, nhìn ra cửa trong đêm mưa, và cảnh trời sáng ở đoạn kết.
## Dùng ảnh của chủ dự án (1344x756); hành khách đã lên tàu đứng cạnh cửa sổ.

const SIZE := Vector2(1344, 756)
const NO_PANE := Vector4(-99, -99, -98, -98)
const SCENES := {
	"car": {
		"panes": [NO_PANE, NO_PANE, NO_PANE, NO_PANE, NO_PANE, NO_PANE],
		"poster": NO_PANE, "night": 1.0, "car": 1.0, "tint": Color(0.92, 0.84, 0.78),
	},
	"night": {
		"panes": [Vector4(-60, 165, 287, 314), Vector4(-60, 333, 287, 566), Vector4(431, 173, 620, 557),
			Vector4(724, 173, 912, 557), Vector4(1058, 177, 1410, 314), Vector4(1058, 333, 1410, 557)],
		"poster": NO_PANE, "night": 1.0, "car": 0.0, "tint": Color(0.72, 0.68, 0.74),
	},
	"dawn": {
		"panes": [Vector4(-60, 178, 173, 527), Vector4(328, 143, 611, 551), Vector4(733, 143, 998, 551),
			Vector4(1148, 178, 1410, 527), NO_PANE, NO_PANE],
		"poster": Vector4(1174, 160, 1304, 310), "night": 0.0, "car": 0.0, "tint": Color(0.95, 0.86, 0.82),
	},
}
var root := Control.new()
var world := Node2D.new()
var picture := Sprite2D.new()
var people: Array[Girl] = []
var speed := 0.0
var scene := ""
var _mat := ShaderMaterial.new()
var _travel := 0.0
var _look := Vector2.ZERO

func _ready() -> void:
	layer = 0
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.add_child(world)
	_mat.shader = load("res://assets/shaders/ride.gdshader")
	picture.centered = false
	picture.material = _mat
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	world.add_child(picture)
	_mat.set_shader_parameter("mask", load("res://assets/scenery/ride_car_mask.png"))
	show_scene("car")

func show_scene(id: String) -> void:
	scene = id
	var s: Dictionary = SCENES[id]
	picture.texture = load("res://assets/scenery/ride_%s.png" % id)
	picture.scale = SIZE / picture.texture.get_size()
	for k in ["panes", "poster", "night", "car"]:
		_mat.set_shader_parameter(k, s[k])
	for g in people:
		g.body.modulate = s.tint

func add_passenger(id: String) -> void:
	var g := Girl.new()
	g.setup(id, false, [])
	g.mirror.visible = false
	g._set_param("wind", 0.25)
	g.body.modulate = SCENES[scene].tint
	world.add_child(g)
	people.append(g)

func clear_people() -> void:
	for g in people:
		g.queue_free()
	people.clear()

func _process(delta: float) -> void:
	if not visible:
		return
	_travel = fmod(_travel + speed * delta * 75.0, 1.0e6)
	var pace := clampf(speed / 16.0, 0.0, 1.0)
	_mat.set_shader_parameter("travel", _travel)
	_mat.set_shader_parameter("blur", pace)
	# Lấp đầy màn hình, chừa chút lề để nhìn quanh theo chuột
	var view := root.size
	var s := maxf(view.x / SIZE.x, view.y / SIZE.y) * 1.035
	var mouse := root.get_local_mouse_position() / view - Vector2(0.5, 0.5)
	_look = _look.lerp(mouse.clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5)), 1.0 - exp(-delta * 4.0))
	var time := Time.get_ticks_msec() * 0.001
	var shake := Vector2(sin(time * 2.1) * 1.2, sin(time * 9.0) * 1.0) * pace
	world.scale = Vector2(s, s)
	# Màn hình dẹt: giữ trọn phần trên của ảnh, chỉ cắt bớt sàn tàu nằm sau khung thoại
	var corner := Vector2(view.x * 0.5 - SIZE.x * 0.5 * s, -0.0175 * SIZE.y * s)
	world.position = corner - _look * SIZE * 0.03 * s + shake
	var left := -world.position.x / s
	for i in people.size():
		var g := people[i]
		if scene == "car":
			# Đứng trên sàn toa; càng lùi về cuối toa thì càng nhỏ (đường chân trời ở y = 326)
			var floor_y := clampf((view.y - 146.0 - world.position.y) / s, 552.0, 608.0)
			g.scale = Vector2.ONE * 1.15 * (floor_y - 326.0) / g.height
			g.position = Vector2(815.0 + i * 95.0, floor_y)
			g.rotation = 0.0
			continue
		g.scale = Vector2.ONE * 660.0 / g.height
		g.position = Vector2(maxf(205.0, left + 130.0) + i * 850.0, 880.0)
		g.rotation = sin(time * 1.7 + i) * 0.006 * pace
