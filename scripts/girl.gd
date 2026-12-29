class_name Girl
extends Node2D
## Nhân vật đứng ở nhà ga. Gốc tọa độ nằm ở bàn chân.

## Đỉnh đầu và bàn chân trong ảnh (pixel), và chiều cao trong cảnh rộng 1344x756.
const META := {
	"yuki": [70, 1712, 472.0],
	"shiro": [86, 1675, 458.0],
}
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
var _tex := {}
var _blink := 0.0
var _shut := 0.0
var _phase := randf() * TAU

func setup(p_id: String, monster: bool, p_clues: Array) -> void:
	id = p_id
	is_monster = monster
	clues = p_clues
	for s in ["idle", "blink", "monster", "smile"]:
		var path := "res://assets/characters/%s/%s.png" % [id, s]
		if ResourceLoader.exists(path):
			_tex[s] = load(path)
	var m: Array = META[id]
	height = m[2]
	var k: float = height / (m[1] - m[0])
	var size: Vector2 = _tex.idle.get_size()
	_mat.shader = load("res://assets/shaders/girl_2d.gdshader")
	_mat.set_shader_parameter("wind", 0.0 if "wind" in clues else 1.0)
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
