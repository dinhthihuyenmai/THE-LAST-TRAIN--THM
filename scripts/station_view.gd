class_name StationView
extends CanvasLayer
## Cảnh dừng ở nhà ga, dùng ảnh nền của chủ dự án (1344x756).
## Ba lớp phóng to khác nhau để tạo chiều sâu: sân ga, nhân vật, khung cửa toa tàu.

const SIZE := Vector2(1344, 756)
const FEET_Y := 592.0
const SAKURA_ZOOM := 1.1
const SAKURA_AT := Vector2(308 - 680 * 1.1, 592 - 540 * 1.1)
var root := Control.new()
var back := Node2D.new()
var actors := Node2D.new()
var front := Node2D.new()
var door := Node2D.new()
var close := 0.0       # 0: thấy cả người, 1: khung cận khi nói chuyện
var target := 0.0
var look := Vector2(655, 330)
var shake := 0.0
var away := 0.0        # tàu đã rời ga bao xa khi nhìn lại qua cửa sổ
var looking_back := false
var _pics := {}
var _outside := Sprite2D.new()
var _frame := Sprite2D.new()
var _glass := preload("res://assets/scenery/train_frame_clean.webp")
var _rain_frame := preload("res://assets/scenery/train_frame.png")
var _rain: ColorRect
var _petals := CPUParticles2D.new()

func _ready() -> void:
	layer = 0
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_pics.midnight = _picture("res://assets/scenery/station_rain.png")
	# Ga Sakuragawa: ảnh 1405x736, đặt sao cho mép sân ga nằm dưới chân nhân vật
	_pics.sakuragawa = _picture("res://assets/scenery/station_sakuragawa.png")
	_pics.sakuragawa.scale = Vector2.ONE * SAKURA_ZOOM * 1405.0 / _pics.sakuragawa.texture.get_width()
	_pics.sakuragawa.position = SAKURA_AT
	# Ga làng cổ: ảnh cắt phần ngoài cửa, đẩy lên để chân nhân vật đứng trên sân ga
	_pics.village = _picture("res://assets/scenery/station_village.png")
	_pics.village.scale = Vector2(0.5, 0.5)
	_pics.village.position = Vector2(280, 50)
	# Dịch kiệu hoa vào khung cửa chính, để chân cô dâu ở phía trên đường ray.
	_pics.wedding = _picture("res://assets/scenery/station_wedding.webp")
	_pics.wedding.position = Vector2(102, 60)
	_pics.lantern = _picture("res://assets/scenery/station_lantern.png")
	_pics.lantern.scale = Vector2(0.5, 0.5)
	_pics.lantern.position = Vector2(280, 50)
	# Ga của Diệp Hồng: tạm dùng ảnh làng cổ lật ngược, nhuộm xanh ánh trăng
	_pics.moonlit = _picture("res://assets/scenery/station_village.png")
	_pics.moonlit.flip_h = true
	_pics.moonlit.scale = Vector2(0.5, 0.5)
	_pics.moonlit.position = Vector2(280, 50)
	_pics.moonlit.modulate = Color(0.52, 0.54, 0.76)
	# Ga London: chọn khoảng sân ga giữa hai đường ray, có đoàn tàu lướt qua phía sau
	_pics.london = _picture("res://assets/scenery/station_london.png")
	_pics.london.scale = Vector2(0.78, 0.78)
	_pics.london.position = Vector2(672 - 1450 * 0.78, FEET_Y - 910 * 0.78)
	_pics.vietnam = _picture("res://assets/scenery/station_vietnam.webp")
	_pics.sunset = _picture("res://assets/scenery/station_sunset.webp")
	# Giữ chân Eleanor trên sân ga bên trái, bên trong mép đường ray.
	_pics.sunset.scale = Vector2.ONE * 1.16
	_pics.sunset.position = Vector2(298, -208)
	_pics.chapel = _picture("res://assets/scenery/cathedral.webp")
	_pics.chapel.modulate = Color(1.0, 0.94, 0.82)
	_pics.cathedral = _picture("res://assets/scenery/cathedral.webp")
	_pics.cathedral.modulate = Color(0.64, 0.71, 0.88)
	# Nền phụ phủ cả màn hình, kể cả lúc lùi máy nhìn lại ga.
	_outside.modulate = Color(0.64, 0.64, 0.7)
	_outside.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(_outside)
	for p in _pics.values():
		back.add_child(p)
	_rain = _rain_sheet(0.22)
	back.add_child(_rain)
	_add_petals()
	set_station("midnight")
	front.add_child(door)
	_build_door()
	_frame.centered = false
	_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	front.add_child(_frame)
	# Mép toa tối trên màn hình dài. Không soi gương cửa sổ và áp phích.
	for x in [-SIZE.x, SIZE.x]:
		var panel := ColorRect.new()
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.color = Color("100d10")
		panel.size = SIZE
		panel.position.x = x
		front.add_child(panel)
	for n in [back, actors, front]:
		root.add_child(n)
	visible = false

## Tỉ lệ để thấy trọn chiều cao ảnh; màn hình quá rộng thì mới cắt bớt trên dưới
static func fit(view: Vector2) -> float:
	return maxf(view.y / SIZE.y, view.x / (SIZE.x * 1.4))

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

func set_station(id: String) -> void:
	for k in _pics:
		_pics[k].visible = k == id
	var scene: Sprite2D = _pics[id]
	_outside.texture = scene.texture
	_outside.flip_h = scene.flip_h
	_outside.self_modulate = scene.modulate
	# Ga mưa đã vẽ sẵn hai ô kính. Ga khác nhìn xuyên ra đúng cảnh.
	_frame.texture = _rain_frame if id == "midnight" else _glass
	_frame.scale = SIZE / _frame.texture.get_size()
	_fit_outside()
	var rainy := id in ["midnight", "lantern"]
	_petals.visible = not rainy and id not in ["london", "wedding", "cathedral", "chapel", "sunset", "vietnam"]
	_rain.visible = id not in ["cathedral", "chapel", "sunset", "vietnam"]
	_rain.material.set_shader_parameter("strength", 0.22 if rainy else 0.09)

## Cánh hoa anh đào rơi chéo qua sân ga
func _add_petals() -> void:
	var g := GradientTexture2D.new()
	g.width = 16
	g.height = 16
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.offsets = PackedFloat32Array([0.0, 0.75, 1.0])
	g.gradient.colors = PackedColorArray([Color("f3c3dc"), Color("d99abf"), Color(0.85, 0.6, 0.75, 0.0)])
	_petals.texture = g
	_petals.amount = 26
	_petals.lifetime = 9.0
	_petals.preprocess = 9.0
	_petals.position = Vector2(760, 70)
	_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_petals.emission_rect_extents = Vector2(420, 10)
	_petals.direction = Vector2(-0.35, 1)
	_petals.spread = 12.0
	_petals.gravity = Vector2(-3, 4)
	_petals.initial_velocity_min = 45.0
	_petals.initial_velocity_max = 85.0
	_petals.angle_max = 360.0
	_petals.angular_velocity_min = -90.0
	_petals.angular_velocity_max = 90.0
	_petals.scale_amount_min = 0.22
	_petals.scale_amount_max = 0.5
	back.add_child(_petals)

## Nhìn lại qua cửa sổ khi tàu đã chạy: cả nhà ga lùi xa dần, cô ấy vẫn đứng đó
func look_back(g: Girl) -> void:
	looking_back = true
	away = 0.0
	close = 0.0
	target = 0.0
	door.position.x = 0
	g.scale = Vector2.ONE * 0.44
	create_tween().tween_property(self, "away", 1.0, 5.0).set_trans(Tween.TRANS_SINE)

func reset() -> void:
	looking_back = false
	away = 0.0
	door.position.x = 0
	close = 0.0
	target = 0.0
	shake = 0.0

## Vị trí của một điểm trên người nhân vật trên màn hình
func screen_point(g: Girl) -> Vector2:
	return actors.position + (g.position - Vector2(0, g.height * 0.75)) * actors.scale

## Nhát chém chéo qua người quái vật
func slash(g: Girl) -> void:
	add_slash(root, actors.position + (g.position - Vector2(0, g.height * 0.62)) * actors.scale, actors.scale.x)

static func add_slash(on: Control, at: Vector2, k: float) -> void:
	var s := Slash.new()
	s.from = at + Vector2(230, -190) * k
	s.to = at + Vector2(-230, 170) * k
	s.bend = 55.0 * k
	s.width = 20.0 * k
	on.add_child(s)
	s.play(0.16)

func focus_on(g: Girl) -> void:
	look = Vector2(g.position.x, FEET_Y - g.height)

func _fit_outside() -> void:
	var ratio := root.size / _outside.texture.get_size()
	_outside.scale = Vector2.ONE * maxf(ratio.x, ratio.y) * 1.08
	_outside.position = root.size * 0.5

func _process(delta: float) -> void:
	if not visible:
		return
	_fit_outside()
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
	if _pics.wedding.visible:
		zb = lerpf(1.0, 1.55, k)
		bc = wide.lerp(Vector2(650, 330), k)
	if _pics.sakuragawa.visible:
		# Lùi ra hơn một chút để thấy trọn biển tên ga
		zb = lerpf(1.0, 1.5, k)
		bc = wide.lerp(Vector2(655, 300), k)
	if looking_back:
		_look_back(base, mid, wide)
		return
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

func _look_back(base: float, mid: Vector2, wide: Vector2) -> void:
	_place(front, base, wide, mid)
	# Điểm đứng của cô ấy trên sân ga trong ảnh gốc (890, 512)
	var stand := SAKURA_AT + Vector2(890, 512) * SAKURA_ZOOM
	var z := lerpf(0.94, 0.835, away)
	var at := mid + (Vector2(lerpf(700, 800, away), lerpf(560, 552, away)) - wide) * base
	back.scale = Vector2.ONE * base * z
	back.position = at - stand * base * z
	actors.scale = back.scale
	actors.position = at - Vector2(640, FEET_Y) * base * z

func _place(n: Node2D, s: float, c: Vector2, mid: Vector2) -> void:
	n.scale = Vector2(s, s)
	n.position = mid - c * s
