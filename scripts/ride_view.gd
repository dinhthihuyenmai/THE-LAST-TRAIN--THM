class_name RideView
extends CanvasLayer
## Tàu chạy: nhìn dọc toa, nhìn ra cửa trong đêm mưa, và cảnh trời sáng ở đoạn kết.
## Tọa độ bố cục tính trên khung chuẩn 1344 × 756.

const SIZE := Vector2(1344, 756)
const HORIZON := 326.0  # đường chân trời trong ảnh toa tàu
const NO_PANE := Vector4(-99, -99, -98, -98)
const SCENES := {
	"vietnam_night": {
		"panes": [Vector4(-60, 189, 180, 532), Vector4(308, 95, 1016, 756), Vector4(1146, 189, 1410, 532), NO_PANE, NO_PANE, NO_PANE],
		"poster": Vector4(1174, 160, 1304, 310), "night": 1.0, "car": 0.0, "tint": Color(0.76, 0.78, 0.86),
	},
	"vietnam_day": {
		"panes": [Vector4(-60, 189, 180, 532), Vector4(308, 95, 1016, 756), Vector4(1146, 189, 1410, 532), NO_PANE, NO_PANE, NO_PANE],
		"poster": Vector4(1174, 160, 1304, 310), "night": 0.0, "car": 0.0, "tint": Color(0.98, 0.96, 0.90),
	},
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
const CAR_U := preload("res://assets/scenery/car_u.webp")
const TUYET_SEATED := preload("res://assets/characters/tuyet/seated.webp")
const TUYET_STANDING := preload("res://assets/characters/tuyet/idle.webp")
# Tọa độ chân và chiều cao. Hai chỗ trên ghế trái có độ sâu khác nhau.
const SEATS := {
	"yuki": Vector3(114, 616, 314),
	"tuyet": Vector3(275, 544, 266),
	"victoria_ride": Vector3(515, 522, 248),
}
# Chừa lối giữa cho người soát vé. Hàng gần đứng thấp hơn trên mặt sàn.
const STANDING := {
	"lien": Vector3(690, 590, 370),
	"amelia": Vector3(370, 580, 372),
	"hong_ride": Vector3(900, 536, 332),
	"dao": Vector3(1070, 580, 372),
}
const YUKI_SEATED := preload("res://assets/characters/yuki/seated.webp")
const YUKI_STANDING := preload("res://assets/characters/yuki/idle.webp")
var root := Control.new()
const DOOR_CAPACITY := 5  # Hai vị trí phía trước, ba vị trí phía sau.
var passenger_layer := Node2D.new()
var world := Node2D.new()
var picture := Sprite2D.new()
var people: Array[Girl] = []
var guest: Girl          # người vừa bước vào, đứng ngay trước mặt
var ritual_shade := ColorRect.new()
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
	ritual_shade.color = Color(0.01, 0.01, 0.03, 0.4)
	ritual_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ritual_shade.z_index = -1
	ritual_shade.size = SIZE
	ritual_shade.visible = false
	world.add_child(ritual_shade)
	world.add_child(passenger_layer)
	# Khóa hiệu ứng chuyển động vào ô kính, tránh phủ lên gỗ và ghế.
	var mask := Image.create_empty(1344, 756, false, Image.FORMAT_L8)
	mask.fill(Color.BLACK)
	for x in [322, 464, 606, 749, 891]:
		mask.fill_rect(Rect2i(x, 177, 131, 148), Color.WHITE)
	for x in [0, 94, 175]:
		var w := 71 if x == 0 else 60 if x == 94 else 50
		var y := 156 if x == 0 else 181 if x == 94 else 198
		for edge in [x, 1344 - x - w]:
			mask.fill_rect(Rect2i(edge, y, w, 336 - y), Color.WHITE)
	_mat.set_shader_parameter("mask", ImageTexture.create_from_image(mask))
	show_scene("car")

func _passenger_pose(g: Girl) -> void:
	g.body.modulate = SCENES[scene].tint
	if g.id == "amelia":
		g.body.texture = preload("res://assets/characters/amelia/welcome.webp")
	elif g.id == "yuki":
		g.body.texture = YUKI_SEATED if scene == "car" else YUKI_STANDING
	elif g.id == "victoria_ride":
		var seated := scene == "car"
		g.body.texture = preload("res://assets/characters/victoria/seated.webp") if seated else preload("res://assets/characters/victoria/ride.webp")
		var feet := 1986.0 if seated else 1329.0
		var top := 52.0 if seated else 20.0
		g.body.offset = Vector2(-g.body.texture.get_width() * 0.505, -feet)
		g.body.scale = Vector2.ONE * g.height / (feet - top)
	elif g.id == "tuyet":
		g.body.texture = TUYET_SEATED if scene == "car" else TUYET_STANDING
		g.body.offset = Vector2(-632, -1668) if scene == "car" else Vector2(-678.72, -1758)
		g.body.scale = Vector2.ONE * g.height / (1628.0 if scene == "car" else 1673.0)

func _update_group_visibility() -> void:
	# Giữ trạng thái riêng của từng người trong nghi thức và cảnh soát vé.
	passenger_layer.visible = scene == "car" or people.size() <= DOOR_CAPACITY

func show_scene(id: String) -> void:
	scene = id
	_update_group_visibility()
	var s: Dictionary = SCENES[id]
	if id == "car":
		picture.texture = CAR_U
	else:
		var ext := "webp" if id.begins_with("vietnam_") else "png"
		picture.texture = load("res://assets/scenery/ride_%s.%s" % [id, ext])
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
	passenger_layer.add_child(g)
	people.append(g)
	_update_group_visibility()

func welcome(id: String) -> Girl:
	guest = Girl.new()
	guest.setup(id, id not in ["agnes", "eleanor", "lien"], [])
	guest.mirror.visible = false
	if id == "kuchi":
		guest.smile(0.01)
	guest._set_param("wind", 0.1)
	guest.body.modulate = SCENES[scene].tint
	near = 1.0 if id == "eleanor" else 0.0
	world.add_child(guest)
	return guest

func slash(g: Girl) -> void:
	StationView.add_slash(root, world.position + (g.position - Vector2(0, g.height * 0.62) * g.scale) * world.scale, world.scale.x * g.scale.x)

func set_ritual_focus(active: bool) -> void:
	ritual_shade.visible = active
	for passenger in people:
		passenger.visible = not active
	near = 1.0 if active else 0.0

func dismiss() -> void:
	if guest:
		guest.queue_free()
		guest = null

func clear_people() -> void:
	dismiss()
	for g in people:
		g.queue_free()
	people.clear()
	_update_group_visibility()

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
	if scene == "car":
		s = view.x / SIZE.x
	var mouse := root.get_local_mouse_position() / view - Vector2(0.5, 0.5)
	_look = _look.lerp(mouse.clamp(Vector2(-0.5, -0.5), Vector2(0.5, 0.5)), 1.0 - exp(-delta * 4.0))
	var time := Time.get_ticks_msec() * 0.001
	var shake := Vector2(sin(time * 2.1) * 1.2, sin(time * 9.0) * 1.0) * pace
	world.scale = Vector2(s, s)
	# Màn hình dẹt: giữ trọn phần trên của ảnh, chỉ cắt bớt sàn tàu nằm sau khung thoại
	var corner := Vector2(view.x * 0.5 - SIZE.x * 0.5 * s, -0.0175 * SIZE.y * s)
	world.position = corner - _look * SIZE * 0.03 * s + shake
	if scene == "car":
		# Cố định toàn bộ chiều ngang ghế. Màn hình dài cắt bớt trần trước.
		world.position = Vector2(0, (view.y - SIZE.y * s) * 0.72)
		if not ritual_shade.visible and view.y < SIZE.y * s - 8:
			world.position.y += shake.y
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
		# Ảnh rơi lệ có thêm khoảng khói trên đỉnh, căn theo khuôn mặt.
		if guest.id == "agnes" and guest._form == "fade":
			feet -= tall * 0.13
		guest.scale = Vector2.ONE * tall / guest.height
		guest.position = Vector2(672.0, feet)
	if not passenger_layer.visible:
		return
	for i in people.size():
		var g := people[i]
		if scene == "car":
			var spot: Vector3 = SEATS.get(g.id, STANDING.get(g.id, Vector3(672, 536, 332)))
			g.position = Vector2(spot.x, spot.y)
			g.scale = Vector2.ONE * spot.z / g.height
			g.rotation = 0.0
			g.z_index = 0 if spot.y > 550 else -1
			continue
		g.z_index = 0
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

## Chỗ đứng trên sàn toa, ngay trên khung thoại
func _floor_y(view: Vector2, s: float) -> float:
	return clampf((view.y - 146.0 - world.position.y) / s, 552.0, 608.0)

## Người đứng ở sàn càng gần thì càng cao
func _tall(floor_y: float) -> float:
	return 1.15 * (floor_y - HORIZON)
