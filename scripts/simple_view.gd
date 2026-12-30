class_name SimpleView
extends Node
## Chế độ vẽ đơn giản cho máy không có WebGL2: mỗi khung hình gom những gì đang hiện
## trên màn hình rồi gửi sang trang web (shell/simple.js) để vẽ bằng canvas 2D.

var _js: JavaScriptObject
var _sent := {}
var _fonts := {}
var _items := []

static func needed() -> bool:
	return OS.has_feature("web") and bool(JavaScriptBridge.eval("!!window.TLT_SIMPLE_ON"))

func _ready() -> void:
	_js = JavaScriptBridge.get_interface("TLT2D")
	Engine.max_fps = 30
	process_priority = 1000

func _process(_delta: float) -> void:
	var layers := []
	for n in get_parent().get_children():
		if n is CanvasLayer and n.visible:
			layers.append(n)
	layers.sort_custom(func(a, b): return a.layer < b.layer if a.layer != b.layer else a.get_index() < b.get_index())
	var out := []
	for l in layers:
		_items = []
		for c in l.get_children():
			_walk(c, Color.WHITE, 0)
		# z_index nhỏ vẽ trước; cùng z thì giữ thứ tự trong cây
		for i in _items.size():
			_items[i][1] = i
		_items.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
		for i in _items:
			out.append(i[2])
	var size := get_viewport().get_visible_rect().size
	_js.draw(JSON.stringify({"w": size.x, "h": size.y, "d": out}))

func _rgb(c: Color) -> Array:
	return [snappedf(c.r, 0.004), snappedf(c.g, 0.004), snappedf(c.b, 0.004), snappedf(c.a, 0.004)]

func _put(n: CanvasItem, z: int, a: float, d: Dictionary) -> void:
	var m := n.get_global_transform_with_canvas()
	d.m = [m.x.x, m.x.y, m.y.x, m.y.y, m.origin.x, m.origin.y]
	d.a = a
	_items.append([z, 0, d])

func _walk(n: Node, up: Color, z: int) -> void:
	if not (n is CanvasItem) or not n.visible:
		return
	var c: Color = up * n.modulate
	if c.a < 0.004:
		return
	z = z + n.z_index if n.z_as_relative else n.z_index
	var own: Color = c * n.self_modulate
	var clip: bool = n is Control and n.clip_contents
	if clip:
		var r: Rect2 = n.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, n.size)
		_items.append([z, 0, {"k": "clip", "r": [r.position.x, r.position.y, r.size.x, r.size.y]}])
	if n is Sprite2D:
		_sprite(n, own, z)
	elif n is ColorRect:
		if n.material:
			_put(n, z, own.a, {"k": "rain", "r": [n.size.x, n.size.y], "strength": n.material.get_shader_parameter("strength")})
		elif n.color.a * own.a > 0.004:
			_put(n, z, own.a, {"k": "rect", "r": [n.size.x, n.size.y], "c": _rgb(n.color * Color(own.r, own.g, own.b))})
	elif n is TextureRect:
		_texture_rect(n, own, z)
	elif n is Label:
		_text(n, own, z, n.text, n.size, n.horizontal_alignment, n.autowrap_mode != TextServer.AUTOWRAP_OFF, n.get_theme_color("font_color"), 0.0, false)
	elif n is Button:
		var mode: String = {Button.DRAW_HOVER: "hover", Button.DRAW_PRESSED: "pressed", Button.DRAW_HOVER_PRESSED: "pressed", Button.DRAW_DISABLED: "disabled"}.get(n.get_draw_mode(), "normal")
		_style(n, own, z, n.get_theme_stylebox(mode))
		_text(n, own, z, n.text, n.size, n.alignment, n.autowrap_mode != TextServer.AUTOWRAP_OFF, n.get_theme_color("font_color"), 12.0, true)
	elif n is PanelContainer:
		_style(n, own, z, n.get_theme_stylebox("panel"))
	elif n is Polygon2D:
		_poly(n, own, z, n.polygon, n.color)
	elif n is Slash:
		for b in n.blades():
			_poly(n, own, z, b[0], b[1])
	elif n is CPUParticles2D:
		_put(n, z, own.a, {"k": "petals"})
	for x in n.get_children():
		_walk(x, c, z)
	if clip:
		_items.append([z, 0, {"k": "end"}])

func _poly(n: CanvasItem, own: Color, z: int, points: PackedVector2Array, color: Color) -> void:
	var p := []
	for v in points:
		p.append(snappedf(v.x, 0.1))
		p.append(snappedf(v.y, 0.1))
	if p.size() > 5:
		_put(n, z, own.a, {"k": "poly", "p": p, "c": _rgb(color * Color(own.r, own.g, own.b))})

func _sprite(s: Sprite2D, own: Color, z: int) -> void:
	if s.texture == null:
		return
	var size := s.texture.get_size()
	var at := s.offset - (size * 0.5 if s.centered else Vector2.ZERO)
	if s.texture is GradientTexture2D:
		_glow(s, own, z, s.texture, Rect2(at, size))
		return
	var d := {"k": "pic", "t": _picture(s.texture), "r": [at.x, at.y, size.x, size.y], "c": _rgb(own)}
	if s.region_enabled:
		d.k = "wide"
		d.r = [at.x, at.y, s.region_rect.size.x, s.region_rect.size.y]
	if s.flip_h:
		d.flip = true
	var m := s.material as ShaderMaterial
	if m and m.shader.resource_path.ends_with("girl_2d.gdshader"):
		var fx := {}
		for k in ["smile", "morph", "bow", "contort"]:
			var v = m.get_shader_parameter(k)
			if v != null and v > 0.001:
				fx[k] = snappedf(v, 0.001)
		for k in [["smile", "tex3"], ["morph", "tex2"]]:
			if fx.has(k[0]) and m.get_shader_parameter(k[1]):
				fx[k[1]] = _picture(m.get_shader_parameter(k[1]))
			else:
				fx.erase(k[0])
		d.fx = fx
	elif m and m.shader.resource_path.ends_with("ride.gdshader"):
		d.k = "ride"
		d.panes = []
		if m.get_shader_parameter("car") < 0.5:
			for p in m.get_shader_parameter("panes"):
				if p.x > -90.0:
					d.panes.append([p.x, p.y, p.z, p.w])
		d.travel = m.get_shader_parameter("travel")
		d.blur = m.get_shader_parameter("blur")
		d.night = m.get_shader_parameter("night") > 0.5
	_put(s, z, own.a, d)

func _texture_rect(r: TextureRect, own: Color, z: int) -> void:
	if r.texture == null:
		return
	var size := r.texture.get_size()
	var to := Rect2(Vector2.ZERO, r.size)
	if r.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
		var k := minf(r.size.x / size.x, r.size.y / size.y)
		to = Rect2((r.size - size * k) * 0.5, size * k)
	if r.texture is GradientTexture2D:
		_glow(r, own, z, r.texture, to)
	else:
		_put(r, z, own.a, {"k": "pic", "t": _picture(r.texture), "r": [to.position.x, to.position.y, to.size.x, to.size.y], "c": _rgb(own)})

func _glow(n: CanvasItem, own: Color, z: int, t: GradientTexture2D, to: Rect2) -> void:
	var stops := []
	for i in t.gradient.offsets.size():
		var c := t.gradient.colors[i]
		stops.append([t.gradient.offsets[i], c.r, c.g, c.b, c.a])
	_put(n, z, own.a, {"k": "glow", "r": [to.position.x, to.position.y, to.size.x, to.size.y], "stops": stops, "c": _rgb(own)})

func _style(n: Control, own: Color, z: int, s: StyleBox) -> void:
	if s is StyleBoxFlat:
		_put(n, z, own.a, {"k": "box", "r": [n.size.x, n.size.y], "s": {"bg": _rgb(s.bg_color), "edge": _rgb(s.border_color), "rad": s.corner_radius_top_left}})

func _text(n: Control, own: Color, z: int, text: String, size: Vector2, align: int, wrap: bool, color: Color, pad: float, mid: bool) -> void:
	if text == "":
		return
	var font := n.get_theme_font("font")
	var px := n.get_theme_font_size("font_size")
	var gap := 3.0 if n is Label else 0.0
	_put(n, z, own.a, {"k": "text", "txt": text, "r": [size.x, size.y], "al": align, "wrap": wrap, "pad": pad, "mid": mid,
		"font": _font(font), "size": px, "asc": font.get_ascent(px), "lh": font.get_height(px) + gap, "c": _rgb(color * Color(own.r, own.g, own.b)),
		"shadow": n is Label and n.get_theme_color("font_shadow_color").a > 0.01})

func _font(f: Font) -> String:
	if not _fonts.has(f):
		_fonts[f] = "game%d" % _fonts.size()
		if f is FontFile:
			_js.font(_fonts[f], Marshalls.raw_to_base64(f.data))
	return _fonts[f]

## Gửi ảnh sang trang web một lần duy nhất: lấy thẳng phần WebP nằm trong file ảnh của game
func _picture(t: Texture2D) -> String:
	var id := t.resource_path
	if _sent.has(id):
		return id
	_sent[id] = true
	var f := FileAccess.open((t as CompressedTexture2D).load_path, FileAccess.READ)
	# Đầu file 36 byte, rồi: kiểu dữ liệu, rộng, cao, số bản thu nhỏ, định dạng, độ dài ảnh lớn nhất
	f.seek(36)
	if f.get_32() != 2:
		push_error("Không phải ảnh WebP: " + id)
		return id
	f.seek(52)
	var n := f.get_32()
	_js.picture(id, Marshalls.raw_to_base64(f.get_buffer(n)))
	return id
