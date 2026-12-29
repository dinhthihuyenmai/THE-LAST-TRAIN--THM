class_name Hud
extends CanvasLayer
## Giao diện: hộp thoại, bảng lựa chọn, màn hình tiêu đề và kết thúc.

signal action(name: String)

const INK := Color("f1ecff")
const GOLD := Color("e2b877")
var body_font: Font = load("res://assets/fonts/BeVietnamPro-Medium.ttf")
var title_font: Font = load("res://assets/fonts/PlayfairDisplay.ttf")
var root := Control.new()
var top := Label.new()
var saved := Label.new()
var speaker := Label.new()
var line := Label.new()
var box := PanelContainer.new()
var choices := VBoxContainer.new()
var tools := HBoxContainer.new()
var buttons := {}
var answers := VBoxContainer.new()
var cover := ColorRect.new()
var card := VBoxContainer.new()
var card_title := Label.new()
var card_text := Label.new()
var card_button := Button.new()
var scare := TextureRect.new()
var flash := ColorRect.new()
var portrait := TextureRect.new()  # người trên tàu đang nói, hiện cạnh khung thoại

func _ready() -> void:
	var theme := Theme.new()
	theme.default_font = body_font
	theme.default_font_size = 22
	theme.set_color("font_color", "Label", INK)
	theme.set_color("font_color", "Button", INK)
	theme.set_color("font_hover_color", "Button", Color.WHITE)
	theme.set_color("font_disabled_color", "Button", Color(INK, 0.4))
	theme.set_stylebox("normal", "Button", _style(Color(0.13, 0.1, 0.27, 0.88), Color(GOLD, 0.45)))
	theme.set_stylebox("hover", "Button", _style(Color(0.26, 0.19, 0.48, 0.95), GOLD))
	theme.set_stylebox("pressed", "Button", _style(Color(0.4, 0.15, 0.3, 0.95), GOLD))
	theme.set_stylebox("focus", "Button", _style(Color(0, 0, 0, 0), GOLD))
	theme.set_stylebox("disabled", "Button", _style(Color(0.1, 0.08, 0.18, 0.6), Color(GOLD, 0.15)))
	theme.set_stylebox("panel", "PanelContainer", _style(Color(0.08, 0.06, 0.17, 0.86), Color(GOLD, 0.35), 18))
	root.theme = theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_shade(top)
	top.position = Vector2(28, 20)
	root.add_child(top)
	_shade(saved)
	root.add_child(saved)
	saved.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	saved.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	saved.offset_left = -28
	saved.offset_right = -28
	saved.offset_top = 20

	var v := VBoxContainer.new()
	speaker.add_theme_color_override("font_color", GOLD)
	speaker.add_theme_font_size_override("font_size", 19)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.custom_minimum_size.y = 58
	v.add_child(speaker)
	v.add_child(line)
	box.add_child(v)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(box)
	box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	box.offset_left = 28
	box.offset_right = -340
	box.offset_top = -134
	box.offset_bottom = -22

	portrait.texture = load("res://assets/characters/dao/face.png")
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	portrait.offset_left = 40
	portrait.offset_right = 240
	portrait.offset_top = -320
	portrait.offset_bottom = -134
	portrait.visible = false
	root.add_child(portrait)

	choices.add_theme_constant_override("separation", 8)
	root.add_child(choices)
	choices.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	choices.offset_left = -318
	choices.offset_right = -28
	choices.offset_top = -400
	choices.offset_bottom = -22
	choices.alignment = BoxContainer.ALIGNMENT_END
	for b in [["wide", "Nhìn toàn cảnh"], ["talk", "Hỏi chuyện"], ["one", "Mở cửa cho cô ấy"], ["all", "Mở cửa cho tất cả"], ["none", "Không mở cửa"]]:
		var btn := Button.new()
		btn.text = b[1]
		btn.custom_minimum_size = Vector2(290, 50)
		btn.focus_mode = Control.FOCUS_NONE
		btn.pressed.connect(func(): action.emit(b[0]))
		choices.add_child(btn)
		buttons[b[0]] = btn
		if b[0] == "talk":
			var gap := Control.new()
			gap.custom_minimum_size.y = 6
			choices.add_child(gap)

	# Ba câu để người chơi chọn, nằm trên các nút mở cửa
	answers.add_theme_constant_override("separation", 8)
	for i in 3:
		var b := Button.new()
		b.custom_minimum_size = Vector2(430, 50)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 20)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): action.emit("answer%d" % i))
		answers.add_child(b)
		buttons["answer%d" % i] = b
	root.add_child(answers)
	answers.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	answers.offset_left = -458
	answers.offset_right = -28
	answers.offset_top = -420
	answers.offset_bottom = -152
	answers.alignment = BoxContainer.ALIGNMENT_END
	answers.visible = false

	scare.texture = load("res://assets/characters/scare.png")
	scare.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scare.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	scare.set_anchors_preset(Control.PRESET_FULL_RECT)
	scare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scare.visible = false
	flash.color = Color(0, 0, 0, 0)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(flash)
	root.add_child(scare)

	cover.color = Color(0.04, 0.03, 0.09, 0.72)
	cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(cover)
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_theme_constant_override("separation", 22)
	cover.add_child(card)
	card_title.add_theme_font_override("font", title_font)
	card_title.add_theme_font_size_override("font_size", 76)
	card_title.add_theme_color_override("font_color", Color("ffe3cf"))
	card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_button.custom_minimum_size = Vector2(280, 58)
	card_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card_button.pressed.connect(func(): action.emit("card"))
	card.add_child(card_title)
	card.add_child(card_text)
	card.add_child(card_button)
	show_choices(false)
	box.visible = false

func _style(bg: Color, border: Color, pad := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.set_content_margin_all(pad)
	return s

func _shade(l: Label) -> void:
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_y", 2)

func say(who: String, text: String, with_face := false) -> void:
	portrait.visible = with_face
	box.visible = true
	speaker.text = who
	speaker.visible = who != ""
	line.text = text

func show_choices(on: bool) -> void:
	choices.visible = on
	answers.visible = false
	buttons.talk.visible = on

func show_answers(list: Array) -> void:
	for i in 3:
		buttons["answer%d" % i].text = list[i][0]
	answers.visible = true
	buttons.talk.visible = false
	buttons.wide.visible = false

func show_card(title: String, text: String, button: String, dim := 0.72) -> void:
	card_title.text = title
	card_text.text = text
	card_button.text = button
	cover.color.a = dim
	cover.visible = true
	box.visible = false
	show_choices(false)

func hide_card() -> void:
	cover.visible = false

## Tối dần (1) hoặc sáng lại (0)
func fade(to: float, time: float) -> void:
	var t := create_tween()
	t.tween_property(flash, "color", Color(0, 0, 0, to), time)
	await t.finished
