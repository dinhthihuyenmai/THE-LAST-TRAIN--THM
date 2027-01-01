class_name RideView
extends CanvasLayer
## Tàu chạy: nhìn dọc toa, nhìn ra cửa trong đêm mưa, và cảnh trời sáng ở đoạn kết.
## Dùng ảnh của chủ dự án (1344x756); hành khách đã lên tàu đứng cạnh cửa sổ.

const SIZE := Vector2(1344, 756)
const HORIZON := 326.0  # đường chân trời trong ảnh toa tàu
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
	"china_day": {
		"panes": [Vector4(-60, 178, 173, 527), Vector4(328, 143, 611, 551), Vector4(733, 143, 998, 551),
			Vector4(1148, 178, 1410, 527), NO_PANE, NO_PANE],
		"poster": Vector4(1174, 160, 1304, 310), "night": 0.0, "car": 0.0, "tint": Color(0.95, 0.9, 0.84),
	},
	"china_night": {
		"panes": [Vector4(-60, 178, 173, 527), Vector4(328, 143, 611, 551), Vector4(733, 143, 998, 551),
			Vector4(1148, 178, 1410, 527), NO_PANE, NO_PANE],
		"poster": Vector4(1174, 160, 1304, 310), "night": 1.0, "car": 0.0, "tint": Color(0.72, 0.68, 0.74),
	},
	"europe_day": {
		"panes": [Vector4(-60, 167, 157, 528), Vector4(316, 131, 610, 553), Vector4(734, 131, 1007, 553),
			Vector4(1163, 164, 1410, 528), NO_PANE, NO_PANE],
		"poster": NO_PANE, "night": 0.0, "car": 0.0, "tint": Color(0.95, 0.86, 0.8),
	},
	"europe_night": {
		"panes": [Vector4(-60, 167, 157, 528), Vector4(316, 131, 610, 553), Vector4(734, 131, 1007, 553),
			Vector4(1163, 164, 1410, 528), NO_PANE, NO_PANE],
		"poster": NO_PANE, "night": 1.0, "car": 0.0, "tint": Color(0.74, 0.68, 0.72),
	},
	"dawn": {
		"panes": [Vector4(-60, 178, 173, 527), Vector4(328, 143, 611, 551), Vector4(733, 143, 998, 551),
			Vector4(1148, 178, 1410, 527), NO_PANE, NO_PANE],
		"poster": Vector4(1174, 160, 1304, 310), "night": 0.0, "car": 0.0, "tint": Color(0.95, 0.86, 0.82),
	},
}
const YUKI_SEAT := Vector2(501, 642)
const YUKI_SEATED := preload("res://assets/characters/yuki/seated.webp")
const YUKI_STANDING := preload("res://assets/characters/yuki/idle.webp")
var root := Control.new()
var world := Node2D.new()
var picture := Sprite2D.new()
var people: Array[Girl] = []
var guest: Girl          # người vừa bước vào, đứng ngay trước mặt
var near := 0.0          # 0: ở cửa toa, 1: sát trước mặt người chơi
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
	picture.z_index = -2
	world.add_child(picture)
	_mat.set_shader_parameter("mask", load("res://assets/scenery/ride_car_mask.png"))
	show_scene("car")

func _passenger_pose(g: Girl) -> void:
	g.body.modulate = SCENES[scene].tint
	if g.id == "yuki":
		g.body.texture = YUKI_SEATED if scene == "car" else YUKI_STANDING

func show_scene(id: String) -> void:
	scene = id
	var s: Dictionary = SCENES[id]
	picture.texture = load("res://assets/scenery/ride_%s.png" % id)
	picture.scale = SIZE / picture.texture.get_size()
	for k in ["panes", "poster", "night", "car"]:
		_mat.set_shader_parameter(k, s[k])
	for g in people:
		_passenger_pose(g)

func add_passenger(id: String) -> void:
	var g := Girl.new()
	# Có ảnh riêng cho lúc đứng trên tàu thì dùng ảnh đó
	g.setup(id + "_ride" if Girl.META.has(id + "_ride") else id, false, [])
	g.mirror.visible = false
	g._set_param("wind", 0.25)
	_passenger_pose(g)
	world.add_child(g)
	people.append(g)

func welcome(id: String) -> Girl:
	guest = Girl.new()
	guest.setup(id, true, [])
	guest.mirror.visible = false
	if id == "kuchi":
		guest.smile(0.01)
	guest._set_param("wind", 0.1)
	guest.body.modulate = SCENES[scene].tint
	near = 0.0
	world.add_child(guest)
	return guest

func slash(g: Girl) -> void:
	StationView.add_slash(root, world.position + (g.position - Vector2(0, g.height * 0.62) * g.scale) * world.scale, world.scale.x * g.scale.x)

func dismiss() -> void:
	if guest:
		guest.queue_free()
		guest = null

func clear_people() -> void:
	dismiss()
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
	# Giữ ghế bên trái trong khung khi người chơi cầm điện thoại dọc.
	if scene == "car" and not guest and people.any(func(g): return g.id == "yuki"):
		world.position.x = minf(0.0, maxf(world.position.x, (110.0 - YUKI_SEAT.x) * s))
	var left := -world.position.x / s
	if guest:
		# Đứng trên cùng mặt sàn với hành khách khác, rồi bước lại gần theo đúng phối cảnh,
		# tới khi chỉ còn thấy từ giữa đùi trở lên
		var k := smoothstep(0.0, 1.0, near)
		var close := view.y * 1.42 / s
		var tall := _tall(_floor_y(view, s)) * pow(close / _tall(_floor_y(view, s)), k)
		var feet := HORIZON + tall / 1.15
		var end := (view.y * 0.06 - world.position.y) / s + close
		# Chỉ canh lại khung hình khi bàn chân đã khuất dưới khung thoại
		feet += (end - HORIZON - close / 1.15) * smoothstep(0.45, 1.0, k)
		if near > 1.0:
			# Sát lại rồi lao tới: phóng to mà đỉnh đầu không lọt khỏi màn hình
			var rush := 1.0 + (near - 1.0) * 1.4
			feet += tall * 0.97 * (rush - 1.0)
			tall *= rush
		guest.scale = Vector2.ONE * tall / guest.height
		guest.position = Vector2(lerpf(600.0 if people.size() > 2 else 640.0, 672.0, k), feet)
	for i in people.size():
		var g := people[i]
		if scene == "car":
			if g.id == "yuki":
				g.scale = Vector2.ONE * 308.0 / g.height
				g.position = YUKI_SEAT
				g.rotation = 0.0
				g.z_index = 0
				continue
			# Đứng trên sàn toa; càng lùi về cuối toa thì càng nhỏ (đường chân trời ở y = 326)
			var floor_y := _floor_y(view, s)
			g.scale = Vector2.ONE * _tall(floor_y) / g.height
			g.position = Vector2(_spot(i), floor_y)
			g.rotation = 0.0
			g.z_index = 0
			continue
		if i >= 2:
			# Người thứ ba trở đi đứng lùi lại phía sau, hai bên cửa rồi tới giữa cửa
			g.z_index = -1
			g.scale = Vector2.ONE * 600.0 / g.height
			g.position = Vector2(maxf(205.0, left + 130.0) + [185.0, 665.0, 425.0][(i - 2) % 3], 850.0)
			g.rotation = sin(time * 1.7 + i) * 0.006 * pace
			continue
		g.scale = Vector2.ONE * 660.0 / g.height
		g.position = Vector2(maxf(205.0, left + 130.0) + i * 850.0, 880.0)
		g.rotation = sin(time * 1.7 + i) * 0.006 * pace

## Vị trí ngang của hành khách thứ i; có người vừa bước vào thì mọi người dạt sang phải
func _spot(i: int) -> float:
	var n := people.size()
	if n <= 2:
		return [815.0, 950.0][i]
	var from: float = 755.0 if guest else [690.0, 600.0, 560.0][mini(n - 3, 2)]
	var to: float = 1070.0 if guest else [1015.0, 1020.0, 1070.0][mini(n - 3, 2)]
	return lerpf(from, to, float(i) / (n - 1))

## Chỗ đứng trên sàn toa, ngay trên khung thoại
func _floor_y(view: Vector2, s: float) -> float:
	return clampf((view.y - 146.0 - world.position.y) / s, 552.0, 608.0)

## Người đứng ở sàn càng gần thì càng cao
func _tall(floor_y: float) -> float:
	return 1.15 * (floor_y - HORIZON)
