class_name Girl
extends Node2D
## Nhân vật đứng ở nhà ga. Gốc tọa độ nằm ở bàn chân.

## Đỉnh đầu và bàn chân trong ảnh (pixel), và chiều cao trong cảnh rộng 1344x756.
const META := {
	"lien": [10, 2036, 474.0],
	"eleanor": [6, 1916, 474.0],
	"amelia": [22, 1679, 474.0],
	"agnes": [21, 1773, 474.0],
	"agnes_demon": [0, 1307, 474.0],
	"victoria_ride": [20, 1329, 474.0],
	"yuki": [25, 1764, 472.0],
	"shiro": [86, 1675, 458.0],
	"dao": [140, 1984, 472.0],
	"hong": [4, 1526, 476.0],
	"hy": [7, 1988, 480.0],
	"bach": [15, 1912, 478.0],
	"tuyet": [85, 1758, 476.0],
	"victoria": [31, 1913, 474.0],
	"evelyn": [11, 2228, 474.0],
	"hong_ride": [4, 1526, 476.0],  # Diệp Hồng khoanh tay khi đứng trên tàu
	"kuchi": [56, 1770, 466.0],
}
## Vị trí mảnh khuôn mặt trong ảnh, và điểm khẩu trang còn vướng vào ngón tay
const FACE_AT := Vector2(429, 188)
const MASK_PIVOT := Vector2(38, 45)
var id := ""
var is_monster := false
var clues: Array = []
var turn := 0          # lượt trò chuyện hiện tại
var smiling := false
var bowed := false     # đang cúi mặt, chưa nhìn lên
var state := "waiting"  # waiting, aboard
var revealed := false
var body := Sprite2D.new()
var height := 460.0
var mirror := Sprite2D.new()
var _mat := ShaderMaterial.new()
var _mask: Array[Sprite2D] = []  # miệng, khẩu trang đã tuột, khẩu trang đang đeo
var _tex := {}
var _blink := 0.0
var _shut := 0.0
var _mood := ""
var _form := ""        # ảnh đang hiện sau khi biến hình
var _paper: Sprite2D   # lá bùa đang dán trên trán
var _glow: Sprite2D
var _pulse: Tween
var _phase := randf() * TAU

func _art_path(pose: String) -> String:
	if id == "agnes_demon" and pose == "idle":
		return "res://assets/characters/agnes/demon_attack.webp"
	if id == "victoria_ride" and pose == "idle":
		return "res://assets/characters/victoria/ride.webp"
	var ext := "webp" if id in ["yuki", "tuyet", "hong", "hong_ride", "agnes", "amelia", "lien"] else "png"
	if id == "hong" and pose == "idle":
		return "res://assets/characters/hong/first.png"
	if id == "hong" and pose == "reply":
		ext = "png"
	return "res://assets/characters/%s/%s.%s" % [id, pose, ext]

func setup(p_id: String, monster: bool, p_clues: Array) -> void:
	id = p_id
	is_monster = monster
	clues = p_clues
	for s in ["idle", "blink", "monster", "smile"]:
		var path := _art_path(s)
		if ResourceLoader.exists(path):
			_tex[s] = load(path)
	var m: Array = META[id]
	height = m[2]
	var k: float = height / (m[1] - m[0])
	var size: Vector2 = _tex.idle.get_size()
	_mat.shader = load("res://assets/shaders/girl_2d.gdshader")
	_mat.set_shader_parameter("wind", 0.0 if "wind" in clues else {"yuki": 0.4, "kuchi": 0.3, "dao": 0.3, "bach": 0.3, "hong": 0.3, "hy": 0.3, "tuyet": 0.3, "evelyn": 0.3, "victoria": 0.3, "agnes": 0.2, "eleanor": 0.18, "amelia": 0.25, "lien": 0.2}.get(id, 1.0))
	_mat.set_shader_parameter("seed", _phase)
	_mat.set_shader_parameter("aspect", size.x / size.y)
	_mat.set_shader_parameter("center", 0.505 if size.x > 1000 else 0.53)
	if _tex.has("monster"):
		_mat.set_shader_parameter("tex2", _tex.monster)
	if _tex.has("smile"):
		_mat.set_shader_parameter("tex3", _tex.smile)
	if not ("shadow" in clues):
		_add_shadow(k, size, m[1])
	body.texture = _tex.idle
	body.centered = false
	body.offset = Vector2(-size.x * 0.505, -m[1])
	body.scale = Vector2(k, k)
	body.material = _mat
	body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(body)
	_blink = randf_range(1.0, 3.0)
	_mat.set_shader_parameter("one_side", 1.0 if id in ["kuchi", "hong", "victoria"] else 0.0)
	if id == "kuchi":
		_prepare_mask()

## Ba mảnh nhỏ đặt đúng chỗ trên khuôn mặt, chỉ hiện khi cô ấy tháo khẩu trang
func _prepare_mask() -> void:
	for n in ["mouth", "hanging", "mask"]:
		var s := Sprite2D.new()
		s.texture = load("res://assets/characters/kuchi/%s.png" % n)
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.offset = -MASK_PIVOT
		s.position = body.offset + FACE_AT + MASK_PIVOT
		s.visible = false
		body.add_child(s)
		_mask.append(s)

## Khẩu trang tuột một bên rồi rũ xuống, để lộ cái miệng rạch tới mang tai
func take_off_mask() -> void:
	for s in _mask:
		s.visible = true
	_mask[1].modulate.a = 0.0
	var m := _mask[2]
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(m, "rotation", 0.12, 0.8)
	t.tween_interval(0.5)
	t.tween_property(m, "rotation", 0.85, 2.2)
	t.parallel().tween_property(m, "scale", Vector2(0.86, 0.8), 2.2)
	t.tween_property(_mask[1], "modulate:a", 1.0, 0.35)
	t.parallel().tween_property(m, "modulate:a", 0.0, 0.45)
	await t.finished

## Biến hẳn thành quỷ
func turn_monster(time: float) -> void:
	_form = "monster"
	revealed = true
	await _slide("morph", 0.0, 1.0, time)
	for s in _mask:
		s.visible = false

## Biến sang một ảnh khác, có thể gọi nhiều lần liên tiếp (người -> hồ ly -> quỷ)
func become(pic: String, time: float) -> void:
	if revealed and _form != "":
		body.texture = _mat.get_shader_parameter("tex2")
	_form = pic
	_mat.set_shader_parameter("tex2", load(_art_path(pic)))
	_set_param("morph", 0.0)
	_set_param("smile", 0.0)
	smiling = false
	revealed = true
	await _slide("morph", 0.0, 1.0, time)

## Bóng dưới chân và hình phản chiếu trên nền gạch ướt
func _add_shadow(k: float, size: Vector2, feet: float) -> void:
	mirror.texture = _tex.idle
	mirror.centered = false
	mirror.offset = Vector2(-size.x * 0.505, -feet)
	mirror.scale = Vector2(k, -k * 0.55)
	mirror.modulate = Color(0.45, 0.42, 0.62, 0.34)
	mirror.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(mirror)
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0, 0, 0.03, 0.85))
	g.gradient.set_color(1, Color(0, 0, 0.03, 0.0))
	var blob := Sprite2D.new()
	blob.texture = g
	blob.scale = Vector2(3.0, 0.42)
	blob.position = Vector2(10, 0)
	add_child(blob)

func _process(delta: float) -> void:
	if revealed:
		return
	if _shut > 0.0:
		_shut -= delta
		if _shut <= 0.0:
			body.texture = _tex.idle
	elif _tex.has("blink") and not ("blink" in clues):
		_blink -= delta
		if _blink <= 0.0:
			close_eyes(0.16)
			_blink = randf_range(1.8, 4.2)

func close_eyes(t: float) -> void:
	if _tex.has("blink"):
		body.texture = _tex.blink
		_shut = t

func hear_whistle() -> bool:
	if "whistle" in clues or id == "shiro":
		return false
	close_eyes(0.6)
	var t := create_tween()
	t.tween_property(body, "position:y", -9.0, 0.07)
	t.tween_property(body, "position:y", 0.0, 0.14)
	return true

## Gật đầu nhẹ
func nod() -> void:
	await _slide("bow", 0.0, 0.5, 0.6)
	await get_tree().create_timer(0.4).timeout
	await _slide("bow", 0.5, 0.0, 0.6)

## Lá bùa bay tới dán lên trán, cả người cứng đờ
## hold: giữ nguyên cho tới khi gọi unseal()
func seal(hold := false) -> void:
	var paper := Sprite2D.new()
	paper.texture = load("res://assets/characters/talisman.png")
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var glow := Sprite2D.new()
	var g := GradientTexture2D.new()
	g.width = 256
	g.height = 256
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(1.0, 0.78, 0.3, 0.5))
	g.gradient.set_color(1, Color(1.0, 0.6, 0.15, 0.0))
	glow.texture = g
	glow.modulate.a = 0.0
	var k := height / 472.0
	var at := Vector2(0, -height * 0.955)
	if id == "agnes_demon":
		at = Vector2(0, -height * 0.72)
	elif id == "bach":
		at = Vector2(-11, -height * 0.925)  # thấp hơn vì có đôi tai hồ ly
	glow.position = at
	add_child(glow)
	add_child(paper)
	paper.position = Vector2(-260, 60) * k
	paper.rotation = -2.4
	paper.scale = Vector2.ONE * 0.5 * k
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(paper, "position", at, 0.45)
	t.tween_property(paper, "rotation", 0.05, 0.45)
	t.tween_property(paper, "scale", Vector2.ONE * 0.1 * k, 0.45)
	await t.finished
	_set_param("stop_at", fmod(Time.get_ticks_msec() * 0.001, 60.0))
	body.modulate = Color(0.78, 0.8, 1.0)
	_paper = paper
	_glow = glow
	_pulse = create_tween().set_loops()
	_pulse.tween_property(glow, "modulate:a", 1.0, 0.25)
	_pulse.tween_property(glow, "modulate:a", 0.55, 0.25)
	if hold:
		return
	await get_tree().create_timer(GameData.SEAL_TIME).timeout
	await unseal()

## Lá bùa chạm vào người thường: không dính, chỉ trượt xuống sàn
func shrug_off() -> void:
	var paper := Sprite2D.new()
	paper.texture = load("res://assets/characters/talisman.png")
	paper.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var k := height / 472.0
	add_child(paper)
	paper.position = Vector2(-260, -height + 60) * Vector2(k, 1)
	paper.rotation = -2.4
	paper.scale = Vector2.ONE * 0.3 * k
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(paper, "position", Vector2(4, -height * 0.8), 0.45)
	t.tween_property(paper, "rotation", 0.05, 0.45)
	t.tween_property(paper, "scale", Vector2.ONE * 0.1 * k, 0.45)
	await t.finished
	await get_tree().create_timer(0.5).timeout
	var f := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	f.tween_property(paper, "position", Vector2(46, -height * 0.32), 1.3)
	f.tween_property(paper, "rotation", 1.9, 1.3)
	f.tween_property(paper, "modulate", Color(0.5, 0.4, 0.35, 0.0), 0.5).set_delay(0.8)
	await f.finished
	paper.queue_free()

## Lá bùa cháy hết, quái vật cử động lại
func unseal() -> void:
	_pulse.kill()
	var b := create_tween().set_parallel()
	b.tween_property(_paper, "modulate", Color(0.25, 0.06, 0.02, 0.0), 0.7)
	b.tween_property(_paper, "position:y", _paper.position.y - 22.0, 0.7)
	b.tween_property(_glow, "modulate", Color(1.0, 0.35, 0.1, 0.0), 0.7)
	await b.finished
	_paper.queue_free()
	_glow.queue_free()
	body.modulate = Color(0.94, 0.93, 1.0)
	_set_param("stop_at", -1.0)

## Trúng nhát chém: giật lùi, vết thương đỏ rực trên người
## cut: có để lại vết chém không
func wounded(cut_open := true) -> void:
	var cut := Slash.new()
	cut.from = Vector2(62, -height * 0.74)
	cut.to = Vector2(-58, -height * 0.5)
	cut.bend = 10.0
	cut.width = 9.0
	if cut_open and ResourceLoader.exists("res://assets/characters/%s/hurt.png" % id):
		# Có ảnh bị thương riêng: đổi ngay khi trúng kiếm
		become("hurt", 0.22)
	if cut_open:
		add_child(cut)
		cut.play(0.12, false)
	else:
		cut.free()
	var was := body.modulate
	body.modulate = Color(2.2, 0.9, 0.9)
	var t := create_tween()
	t.tween_property(body, "position", Vector2(-16, 5), 0.07)
	t.tween_property(body, "position", Vector2(10, 0), 0.09)
	t.tween_property(body, "position", Vector2.ZERO, 0.16)
	t.parallel().tween_property(body, "modulate", was, 0.5)
	await t.finished

## Bị đánh bật: cơ thể cong vặn rồi tan vào bóng đêm
func banish() -> void:
	if is_instance_valid(_paper):
		unseal()
	_slide("contort", 0.0, 0.7, 1.4)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(self, "scale", scale * 0.8, 1.6)
	t.tween_property(self, "modulate", Color(0.35, 0.05, 0.12, 0.0), 1.6)
	await t.finished

## Đứng cúi mặt cho tới khi người chơi nhìn về phía mình
func bow_down() -> void:
	bowed = true
	_set_param("bow", 1.0)

func raise_head() -> void:
	if bowed:
		bowed = false
		_slide("bow", 1.0, 0.0, 1.9)

func smile(time := 1.2) -> void:
	if _tex.has("smile") and not smiling:
		smiling = true
		_slide("smile", 0.0, 1.0, time)

## Nháy mắt một cái
func wink() -> void:
	smile(0.12)
	await get_tree().create_timer(1.1).timeout
	if not revealed:
		stop_smiling(0.15)

## Đổi sang một biểu cảm khác: "" là bình thường, "smile", "cry"...
func express(mood: String, time := 0.35) -> void:
	if mood == _mood and smiling == (mood != ""):
		return
	if smiling:
		smiling = false
		await _slide("smile", 1.0, 0.0, time)
	_mood = mood
	if mood != "":
		_mat.set_shader_parameter("tex3", load(_art_path(mood)))
		smiling = true
		await _slide("smile", 0.0, 1.0, time)

func stop_smiling(time := 0.4) -> void:
	if smiling:
		smiling = false
		_slide("smile", 1.0, 0.0, time)

func reveal() -> void:
	revealed = true
	body.texture = _tex.idle
	_set_param("morph", 1.0)
	body.modulate = Color.WHITE

func _set_param(p: String, v: float) -> void:
	_mat.set_shader_parameter(p, v)

func _slide(p: String, from: float, to: float, time: float) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_method(func(v: float): _set_param(p, v), from, to, time)
	await t.finished

## Cúi đầu, từ từ ngẩng lên mỉm cười, biến hình, rồi cơ thể cong vặn.
func transform_slowly() -> void:
	revealed = true
	body.modulate = Color.WHITE
	if bowed:
		bowed = false
	else:
		await _slide("bow", 0.0, 1.0, 0.5)
	await get_tree().create_timer(0.9).timeout
	# Khi ngẩng lên thì đã mỉm cười
	smile(0.3)
	await _slide("bow", 1.0, 0.0, 1.7)
	await get_tree().create_timer(0.7).timeout
	_set_param("wind", 1.6)
	await _slide("morph", 0.0, 1.0, 1.3)
	var at := 0.0
	for v in [0.45, 0.15, 0.8, 0.4, 1.0]:
		await _slide("contort", at, v, 0.12)
		await get_tree().create_timer(0.09).timeout
		at = v

func set_focus(on: bool) -> void:
	create_tween().tween_property(body, "modulate", Color(0.94, 0.93, 1.0) if on else Color(0.62, 0.6, 0.76), 0.2)
