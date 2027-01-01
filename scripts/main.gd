extends Node
## Vòng chơi: tàu chạy, dừng ga, quan sát, quyết định, kết quả.

var ride := RideView.new()
var hud := Hud.new()
var view := StationView.new()
var sounds := {}
var girls: Array[Girl] = []
var aboard: Array[String] = []
var stop := 0
var left_behind := 0
var phase := "title"
var picked: Girl
var stare := 0.0
var stare_line := 0
var skill := ""     # kỹ năng Thanh Dao dùng ở ga này: warn, seal, hoặc không có
var warned := false
var remark := ""    # nhận xét Victoria sẽ buông ra ở ga này, nếu có
var sure := false   # vào bằng lối riêng: cú phối hợp chắc chắn xảy ra
var charm := false  # đang giữ bùa Hồng Hỷ
var ended_in := "dawn"  # cảnh trời sáng ở đoạn kết, theo vùng đất vừa đi qua
signal chosen(i: int)  # câu trả lời trong phần hỏi đáp trên tàu
var mask_reply := -1
var extra_question := false
var church_mentioned := false
var amelia_used := false
var amelia_roll := 1.0
var tuyet_roll := 1.0
var _intro_volume: Tween
var talk_id := 0  # tăng lên để hủy câu thoại đang chờ

func _ready() -> void:
	randomize()
	add_child(ride)
	add_child(view)
	add_child(hud)
	hud.action.connect(_on_action)
	if SimpleView.needed():
		add_child(SimpleView.new())
	for n in ["train", "whistle", "door", "scream", "heart", "ambient", "chime", "slash", "zither", "gunshot", "ticket"]:
		var p := AudioStreamPlayer.new()
		var st: AudioStreamWAV = load("res://assets/sounds/%s.wav" % n)
		if n in ["train", "ambient", "heart"]:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_end = int(st.get_length() * st.mix_rate)
		p.stream = st
		add_child(p)
		sounds[n] = p
	ride.speed = 9.0
	hud.show_card("The Last Train", "Chuyến tàu cuối cùng\n\nĐưa đúng người lên tàu... hoặc đối mặt với cơn ác mộng.", "Bấm để bắt đầu", 0.5, true)

func _on_action(a: String) -> void:
	match phase:
		"title":
			if a in ["card", "more"]:
				sounds.ambient.play()
				sounds.train.play()
				hud.hide_card()
				_debug_start()
				_shortcut(a == "more")
				_travel()
		"over":
			if a == "card":
				hud.hide_card()
				hud.scare.visible = false
				hud.flash.color = Color(0, 0, 0, 0)
				ride.dismiss()
				ride.set_ritual_focus(false)
				ride.visible = false
				ride.speed = 0.0
				sounds.train.stop()
				view.reset()
				view.visible = true
				_arrive()
		"end":
			if a in ["card", "more"]:
				ride.clear_people()
				ride.show_scene("car")
				aboard.clear()
				amelia_used = false
				_set_charm(false)
				stop = 0
				left_behind = 0
				_shortcut(a == "more")
				hud.hide_card()
				sounds.ambient.volume_db = 0.0
				_travel()
		"quiz":
			if a.begins_with("answer"):
				phase = "result"
				hud.answers.visible = false
				chosen.emit(int(a.right(1)))
		"observe":
			match a:
				"wide":
					view.target = 0.0
					hud.buttons.wide.visible = false
				"talk": _talk()
				"answer0": _answer(0)
				"answer1": _answer(1)
				"answer2": _answer(2)
				"one": _open([picked])
				"all": _open(girls.filter(func(g): return g.state == "waiting"))
				"none": _leave()

func _shortcut(on: bool) -> void:
	sure = on
	if not on:
		return
	for i in GameData.STOPS.size():
		if GameData.SHORTCUT_GIRL in GameData.STOPS[i].girls:
			stop = i
	for id in GameData.SHORTCUT_ABOARD:
		aboard.append(id)
		ride.add_passenger(id)

# --- Tàu chạy -------------------------------------------------------------

func _travel() -> void:
	phase = "travel"
	_status()
	hud.say("", _ride_line())
	if stop > 0 and "tuyet" in GameData.STOPS[stop - 1].girls and "tuyet" in aboard:
		_play_zither(-9.0)
	var t := create_tween()
	t.tween_property(ride, "speed", 16.0, 2.0)
	await get_tree().create_timer(GameData.CAR_TIME).timeout
	if stop == 1 and "yuki" in aboard:
		await _speak("Yuki", "Anh có muốn ăn bánh không? Bánh vừa ra lò lúc em tan làm đấy.")
		await _speak("Yuki", "À… đừng lấy cái nhân cà ri nhé. Em trai em mà biết thì nó lại giận em mất.")
	else:
		await _passenger_chat()
	await hud.fade(1.0, 0.35)
	var here: Dictionary = GameData.STOPS[stop]
	if here.has("day"):
		await _new_land(here)
	else:
		ride.show_scene(here.get("night", "night"))
		hud.say("", here.get("night_line", "Trời đổ mưa. Ngoài cửa kính chỉ còn vài ngọn đèn thưa thớt."))
		await hud.fade(0.0, 0.5)
		await get_tree().create_timer(GameData.RAIN_TIME).timeout
		hud.say("", "Phía trước có ánh đèn. Tàu đang chậm lại...")
	_clear_girls()
	_spawn_girls()
	phase = "braking"
	create_tween().tween_property(ride, "speed", 3.0, 2.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	create_tween().tween_property(sounds.train, "volume_db", -30.0, 3.2)
	await get_tree().create_timer(2.6).timeout
	await hud.fade(1.0, 0.45)
	sounds.train.stop()
	ride.speed = 0.0
	ride.visible = false
	view.reset()
	view.visible = true
	_begin_observe()
	await hud.fade(0.0, 0.8)

## Sang vùng đất mới: trời sáng, rồi lại tối, loa báo ga tiếp theo và còi tàu vang lên
func _new_land(here: Dictionary) -> void:
	ride.show_scene(here.day)
	hud.say("", here.get("day_line", "Trời sáng dần. Tàu băng qua một vùng đất khác..."))
	await hud.fade(0.0, 0.8)
	await _wait(4.0)
	if stop == 3 and "yuki" in aboard:
		await _speak("Yuki","Đẹp quá… Nhưng mà, chúng ta đang ở đâu vậy anh?")
	if stop == 8:
		if "yuki" in aboard:
			await _speak("Yuki","Những tòa nhà kia trông giống trong sách em từng đọc quá. Chúng ta vẫn đang ở Nhật Bản chứ?")
		if "dao" in aboard:
			await _speak("Thanh Dao","Tà khí đã yếu đi rất nhiều từ khi chúng ta đến đây. Có lẽ đêm nay sẽ yên bình hơn một chút.")
	await hud.fade(1.0, 0.5)
	ride.show_scene(here.night)
	hud.say("", here.get("night_line", "Màn đêm lại buông xuống. Những dãy đèn lồng hiện ra trong sương."))
	await hud.fade(0.0, 0.8)
	await _wait(3.0)
	sounds.chime.play()
	hud.say("Loa tàu", "“%s”" % (GameData.ANNOUNCE % here.name))
	await _wait(2.6)
	sounds.whistle.play()
	hud.say("", "Tiếng còi tàu vang dài trong đêm. Tàu đang chậm lại...")

func _passenger_chat() -> void:
	var script_lines: Array = []
	if stop == 0:
		return
	match GameData.STOPS[stop - 1].girls[0]:
		"dao":
			if "dao" in aboard:
				script_lines = [["Thanh Dao","Lạ thật… Bên ngoài tà khí nặng như vậy, trong toa lại yên tĩnh đến bất thường."]]
		"hong":
			if "dao" in aboard and "hong" in aboard:
				script_lines = [["Thanh Dao","Vết máu trên tay cô…"],["Diệp Hồng","Cô nhận ra à?"],["Thanh Dao","Ừm. Thảo nào vẫn còn chút tà khí."],["Diệp Hồng","Yên tâm đi. Thứ để lại vết máu này không đuổi theo chúng ta được nữa đâu."]]
		"tuyet":
			if "tuyet" in aboard:
				script_lines = [["Mộ Dung Tuyết","Tiếng bánh tàu nghe cũng có nhịp đấy chứ. Để ta thử đàn theo nhé?"]]
				if "yuki" in aboard:
					script_lines.append_array([["Yuki","Chị ơi, cây đàn này gọi là gì thế ạ?"],["Mộ Dung Tuyết","Tỳ bà. Muội chưa từng thấy sao?"],["Yuki","Em chỉ thấy trong sách thôi. Chị cho em thử một chút được không?"],["Mộ Dung Tuyết","Được chứ. Nhưng trước tiên… lau vụn bánh trên tay đã nhé."],["Yuki","A! Em xin lỗi!"]])
				elif "hong" in aboard:
					script_lines.append_array([["Diệp Hồng","Khúc đàn này… Tôi từng nghe ở đâu rồi."],["Mộ Dung Tuyết","Có lẽ cô từng ghé qua tửu lâu nơi ta biểu diễn."],["Diệp Hồng","Đàn tiếp đi. Lâu rồi tôi mới được yên tĩnh thế này."]])
		"victoria":
			if "victoria" in aboard:
				if "yuki" in aboard:
					script_lines = [["Victoria","Em lên tàu từ ga nào vậy?"],["Yuki","Ga Nửa Đêm ạ."],["Victoria","Ga Nửa Đêm…? Ở khu nào của London thế?"],["Yuki","London ạ? Nhưng em sống ở Nhật Bản mà."],["Victoria","…Được rồi. Chuyện này bắt đầu thú vị hơn tôi tưởng."]]
				elif "dao" in aboard:
					script_lines = [["Victoria","Những tờ giấy màu vàng kia dùng để làm gì vậy?"],["Thanh Dao","Trừ tà."],["Victoria","Cô thực sự tin vào ma quỷ sao?"],["Thanh Dao","Sau chuyến tàu này, có lẽ cô cũng sẽ tin thôi."]]
				elif "hong" in aboard:
					script_lines = [["Victoria","Tôi có thể hỏi về vết máu trên tay cô không?"],["Diệp Hồng","Không."],["Victoria","…Tôi đoán trước được câu trả lời ấy rồi."]]
	for pair in script_lines:
		await _speak(pair[0], pair[1])

func _ride_line() -> String:
	if stop == 0:
		return "Tàu đang lao đi trong đêm. Trong toa chỉ có một mình bạn."
	if aboard.is_empty():
		return "Tàu lại chạy tiếp. Toa tàu vẫn trống trơn, chỉ có tiếng bánh sắt."
	if aboard[-1] == "yuki":
		return "Tàu lại chạy tiếp. Yuki nhìn ra cửa sổ, ôm túi bánh vào lòng."
	if aboard[-1] == "dao":
		return "Tàu lại chạy tiếp. Thanh Dao đứng lặng dưới ánh đèn, tay vẫn cầm kiếm."
	if aboard[-1] == "hong":
		return "Tàu lại chạy tiếp. Diệp Hồng khoanh tay, lặng lẽ nhìn ra màn đêm."
	if aboard[-1] == "amelia":
		return "Amelia ôm cây trượng, nhìn những ngọn nến xa dần sau ô cửa kính."
	if aboard[-1] == "victoria":
		return "Tàu lại chạy tiếp. Victoria mở cuốn sổ nhỏ, ghi vội vài dòng."
	if aboard[-1] == "tuyet":
		if "tuyet" not in GameData.STOPS[stop - 1].girls:
			return "Mộ Dung Tuyết đặt tay lên dây đàn, lặng nhìn ra ngoài cửa sổ."
		return "Mộ Dung Tuyết ngồi xuống cạnh Yuki, đặt đàn lên đùi rồi khẽ gảy vài nốt." if "yuki" in aboard else "Mộ Dung Tuyết ngồi xuống ghế bên trái, đặt đàn lên đùi rồi khẽ gảy vài nốt."
	return "Tàu lại chạy tiếp. %s đứng lặng dưới ánh đèn, khẽ gật đầu chào bạn." % GameData.REAL_NAMES[aboard[-1]]

func _arrive() -> void:
	# Chơi lại ga vừa thua: người và quái vật được xáo lại
	_clear_girls()
	_spawn_girls()
	_status()
	_begin_observe()

func _spawn_girls() -> void:
	var s: Dictionary = GameData.STOPS[stop]
	view.set_station(s.get("station", "midnight"))
	var ids: Array = s.girls.duplicate()
	ids.shuffle()
	var roles := []
	var monsters := randi_range(s.min_monsters, s.max_monsters)
	for i in ids.size():
		roles.append(i < monsters)
	roles.shuffle()
	for i in ids.size():
		var g := Girl.new()
		var c := GameData.CLUES.duplicate()
		if ids[i] in GameData.CAN_BLINK:
			c.append("blink")
		c.shuffle()
		c = c.slice(0, maxi(1, s.clues)) if roles[i] else []
		if ids[i] == "shiro":
			c = ["shadow", "wind", "whistle"]
		elif ids[i] == "kuchi":
			c = ["cold", "mask", "beauty"]
		elif ids[i] == "hy":
			c = ["bride", "waiting", "face"]
		elif ids[i] == "bach":
			c = ["forgot", "fox", "red_eyes"]
		elif ids[i] == "evelyn":
			c = ["pocket", "nature"]
		g.setup(ids[i], roles[i], c)
		g.position = Vector2(640 + (i - (ids.size() - 1) * 0.5) * 190.0, StationView.FEET_Y)
		view.actors.add_child(g)
		girls.append(g)

func _clear_girls() -> void:
	for g in girls:
		if g.state == "waiting":
			g.queue_free()
	girls.clear()
	picked = null

# --- Quan sát và quyết định ----------------------------------------------

func _amelia_warning() -> void:
	await _wait(0.9)
	hud.cut_in(preload("res://assets/characters/amelia/serious.webp"))
	await _speak("Amelia", "Khoan đã…")
	await hud.cut_out()
	await _speak("Bạn", "Có chuyện gì sao?")
	await _speak("Amelia", "Bộ tu phục ấy… Tôi từng nhìn thấy nó trong một cuốn sách cũ của giáo hội.")
	await _speak("Bạn", "Cô quen cô ấy à?")
	await _speak("Amelia", "Không. Chỉ là… dòng tu đó đã bị giải tán từ rất lâu rồi.")

func _begin_observe() -> void:
	mask_reply = -1
	extra_question = false
	if girls[0].id == "agnes" and "amelia" in aboard:
		phase = "warning"
		hud.show_choices(false)
		girls[0].express("pray", 0.01)
		await _amelia_warning()
	phase = "observe"
	stare = 0.0
	stare_line = 0
	sounds.heart.volume_db = -10
	sounds.heart.play()
	var n := girls.size()
	hud.say(GameData.STOPS[stop].get("name", "Ga Nửa Đêm"), GameData.ARRIVAL[girls[0].id])
	hud.buttons.talk.text = "Hỏi chuyện"
	if girls[0].id == "tuyet":
		# Tiếng tỳ bà nổi lên ngay khi sân ga hiện ra.
		sounds.heart.volume_db = -24.0
		sounds.ambient.volume_db = -8.0
		_play_zither(-1.5)
		_intro_volume = create_tween()
		_intro_volume.tween_property(sounds.zither, "volume_db", -6.0, 1.0).set_delay(2.0)
	talk_id += 1
	for g in girls:
		if g.id == "shiro":
			g.bow_down()
		elif g.id == "agnes" and "amelia" not in aboard:
			g.express("pray", 0.01)
	hud.buttons.none.text = "Không mở cửa"
	hud.show_choices(true)
	hud.buttons.wide.visible = false
	_pick(girls[0])
	skill = ""
	warned = false
	remark = ""
	church_mentioned = false
	# Gieo một lần khi quan sát, không phụ thuộc kỹ năng của đồng đội.
	amelia_roll = randf() if "amelia" in aboard and not amelia_used else 1.0
	tuyet_roll = randf() if "tuyet" in aboard else 1.0
	var is_agnes := girls[0].id == "agnes"
	if is_agnes:
		var roll := randf()
		if OS.has_feature("web") and OS.is_debug_build() and _debug_param("skill") == "remark":
			roll = 0.0
		if GameData.agnes_hint("victoria" in aboard, roll):
			remark = GameData.AGNES_HINT
	elif "victoria" in aboard and girls.any(func(g): return g.is_monster):
		if randf() < GameData.VIC_CHANCE or _debug_param("skill") == "remark":
			remark = GameData.VIC_REMARKS.pick_random()
	if "dao" in aboard and (is_agnes or girls.any(func(g): return g.is_monster)):
		if randf() < GameData.DAO_CHANCE:
			skill = GameData.DAO_SKILLS.pick_random()
		if sure:
			# Lối riêng: để yên cho Hỷ Nương lên tàu, còn quái vật khác thì chắc chắn có cú phối hợp
			if girls[0].id == "hy":
				skill = ""
			elif "hong" in aboard:
				skill = "seal"
		if OS.is_debug_build() and OS.has_feature("web"):
			skill = _debug_param("skill") if _debug_param("skill") in ["seal", "warn", "none"] else skill
	if skill == "warn" and girls[0].id in ["evelyn", "agnes"]:
		skill = ""  # cô ta là con người, Thanh Dao không cảm nhận được tà khí
	_warn(3.2)

## Victoria nhận xét sau khi nghe câu trả lời; bấm nút khác trước thì đợi câu trả lời sau
func _remark() -> void:
	if remark == "":
		return
	var mine := talk_id
	await _wait(6.6 if skill == "warn" and not warned else 3.6)
	if mine != talk_id or phase != "observe" or remark == "":
		return
	hud.say("Victoria", "“%s”" % remark, true)
	remark = ""

## Thanh Dao cảnh báo từ trong toa; bấm hỏi chuyện trước thì đợi tới sau câu trả lời
func _warn(delay: float) -> void:
	if skill != "warn" or warned:
		return
	var mine := talk_id
	await _wait(delay)
	if mine != talk_id or phase != "observe" or warned:
		return
	warned = true
	stare = 0.0
	hud.say("Thanh Dao", "“%s”" % GameData.DAO_WARNING, true)

func _pick(g: Girl) -> void:
	picked = g
	view.focus_on(g)
	for x in girls:
		if x.state == "waiting":
			x.set_focus(x == g)
	var waiting := girls.filter(func(x): return x.state == "waiting").size()
	hud.buttons.all.visible = waiting > 1

## Khi nói chuyện thì chuyển sang khung cận
func _talk() -> void:
	var g := picked
	extra_question = false
	var t: Dictionary = GameData.DIALOGS[g.id][g.turn]
	talk_id += 1
	var mine := talk_id
	view.target = 1.0
	stare = 0.0
	hud.buttons.talk.visible = false
	hud.buttons.wide.visible = false
	g.raise_head()
	if g.id in ["dao", "hong", "tuyet"]:
		g.stop_smiling(0.15)
	if g.id in ["hy", "yuki", "evelyn", "victoria", "agnes", "amelia", "eleanor"]:
		g.express(t.get("mood", ""))
	if g.id == "kuchi":
		g.smile(0.6)  # mắt thâm quầng suốt cuộc trò chuyện
	if t.has("whistle"):
		sounds.whistle.play()
		g.hear_whistle()
		await _wait(0.85)
		if mine != talk_id:
			return
	if t.has("ask"):
		hud.say("Bạn", "“%s”" % t.ask)
		await _wait(2.0)
		if mine != talk_id:
			return
	hud.say(GameData.NAMES[g.id], "“%s”" % t.line)
	hud.show_answers(t.choices)

func _answer(i: int) -> void:
	var g := picked
	if extra_question:
		extra_question = false
		talk_id += 1
		hud.answers.visible = false
		var follow := [["Evelyn", "Có thể nói như vậy. Cô ấy dành khá nhiều thời gian để tìm hiểu về tôi."], ["Victoria", "Ừm. Tôi còn vài câu hỏi mà cô ấy chưa chịu trả lời."], ["Evelyn", "Chỉ là một chút hiểu lầm thôi. Phải không, Victoria?"]]
		hud.say(follow[i][0], "“%s”" % follow[i][1])
		hud.buttons.talk.visible = true
		hud.buttons.wide.visible = true
		var current := talk_id
		await _wait(4.2)
		if current == talk_id and phase == "observe":
			hud.say("Victoria", "“Anh nên cân nhắc thật kỹ trước khi mở cửa.”")
		return
	if g.id == "kuchi" and g.turn == 2:
		mask_reply = i
	var list: Array = GameData.DIALOGS[g.id]
	var c: Array = list[g.turn].choices[i]
	hud.answers.visible = false
	stare = 0.0
	hud.say(GameData.NAMES[g.id], "“%s”" % c[1])
	if c.size() > 2:
		if g.id == "bach":
			g.wink()
		elif c[2] is String:
			g.express(c[2])
		else:
			g.smile()
	g.turn = (g.turn + 1) % list.size()
	hud.buttons.talk.text = "Hỏi lại từ đầu" if g.turn == 0 else "Hỏi tiếp"
	hud.buttons.talk.visible = true
	hud.buttons.wide.visible = true
	_warn(3.0)
	# Victoria chỉ biết về giáo đường sau câu 1A hoặc 3B.
	if g.id == "agnes" and ((g.turn == 1 and i == 0) or (g.turn == 0 and i == 1)):
		church_mentioned = true
	if g.id != "agnes" or church_mentioned:
		_remark()
	if list[(g.turn - 1 + list.size()) % list.size()].has("clue"):
		_notice(list[(g.turn - 1 + list.size()) % list.size()].clue)
	if g.turn == 0 and GameData.CLOSING.has(g.id):
		_closing(g)

## Điều người chơi nhận ra, hiện sau câu trả lời một lúc
func _notice(text: String) -> void:
	var mine := talk_id
	await _wait(4.0)
	if mine == talk_id and phase == "observe":
		hud.say("Manh mối", text)

## Sau lượt cuối, cô ấy xin lên tàu; bấm nút khác thì câu đang chờ bị hủy
func _closing(g: Girl) -> void:
	talk_id += 1
	var mine := talk_id
	await get_tree().create_timer(4.2).timeout
	if mine != talk_id or not is_instance_valid(g):
		return
	if g.id == "evelyn" and "victoria" in aboard:
		for pair in [["Victoria","Đã lâu không gặp, Evelyn."],["Evelyn","Ồ… Victoria. Cô vẫn thích xuất hiện vào những lúc không thích hợp nhỉ?"],["Victoria","Còn cô vẫn thích đi dạo vào những đêm có sương mù."],["Evelyn","Một sở thích vô hại thôi mà."],["Victoria","Tôi cũng mong là vậy."]]:
			if mine != talk_id or phase != "observe":
				return
			await _speak(pair[0], pair[1])
		if mine == talk_id and phase == "observe":
			extra_question = true
			hud.show_answers([["Hai người quen nhau sao?"],["Victoria, cô đang tìm người này à?"],["Giữa hai người đã xảy ra chuyện gì?"]])
		return
	if g.id == "kuchi" and mine == talk_id:
		hud.say("Manh mối", GameData.DIALOGS.kuchi[2].clue)
		await _wait(3.4)
	if mine != talk_id or not is_instance_valid(g):
		return
	if g.id in ["hong", "tuyet"]:
		g.stop_smiling(0.2)
	for l in GameData.CLOSING[g.id]:
		if mine != talk_id:
			return
		hud.say(GameData.NAMES[g.id], "“%s”" % l)
		await _wait(1.4 + l.length() * 0.04)

func _open(list: Array) -> void:
	talk_id += 1
	phase = "result"
	hud.show_choices(false)
	hud.say("", "Cửa tàu mở ra...")
	sounds.door.play()
	view.target = 0.0
	await view.move_door(true)
	# Người thật lên trước, quái vật lên sau cùng
	list.sort_custom(func(a, b): return not a.is_monster and b.is_monster)
	for g in list:
		if g.id == "kuchi":
			await _kuchi_aboard(g)
			return
		if g.id == "hy":
			await _hy_aboard(g)
			return
		if g.id == "agnes":
			await _agnes_aboard(g)
			return
		if g.id == "eleanor":
			await _eleanor_aboard(g)
			return
		if g.id == "evelyn":
			await _eve_aboard(g)
			return
		if g.is_monster:
			if GameData.STORY_OPEN.has(g.id):
				for line in GameData.STORY_OPEN[g.id]:
					await _speak(GameData.NAMES[g.id], line)
			await _attack(g)
			return
		await _board(g)
	sounds.door.play()
	await view.move_door(false)
	var waiting := girls.filter(func(x): return x.state == "waiting")
	if waiting.is_empty():
		_leave()
		return
	phase = "observe"
	hud.buttons.none.text = "Cho tàu chạy"
	hud.show_choices(true)
	hud.say("", "Vẫn còn người đang chờ bên ngoài.")
	_pick(waiting[0])

## Cô gái đeo khẩu trang bước vào toa, đứng trước mặt người chơi rồi tháo khẩu trang
func _kuchi_aboard(g: Girl) -> void:
	var k: Girl = await _step_inside(g)
	await create_tween().tween_property(ride, "near", 1.0, 2.6).set_trans(Tween.TRANS_SINE).finished
	var who: String = GameData.NAMES[g.id]
	var lines: Array = GameData.KUCHI_ABOARD.duplicate()
	if mask_reply >= 0:
		lines[1] = ["Lúc nãy anh nói tôi đẹp… Anh vẫn nghĩ vậy chứ?", "Anh muốn biết tại sao tôi luôn hỏi như vậy phải không?", "Tôi đã hứa sẽ cho anh xem rồi nhỉ?"][mask_reply]
	hud.say(who, "“%s”" % lines[0])
	await _wait(2.8)
	hud.say(who, "“%s”" % lines[1])
	await _wait(3.6)
	sounds.heart.volume_db = -6
	sounds.heart.play()
	create_tween().tween_property(sounds.train, "volume_db", -22.0, 2.0)
	hud.say("", "Cô từ từ tháo khẩu trang.")
	create_tween().tween_property(ride, "near", 1.3, 3.6).set_trans(Tween.TRANS_SINE)
	await k.take_off_mask()
	hud.say(who, "“%s”" % lines[2])
	await _wait(2.4)
	hud.say("", "Miệng cô kéo dài đến tận hai bên má.")
	await k.turn_monster(1.6)
	await _wait(1.0)
	hud.say(who, "“%s”" % lines[3])
	await _wait(2.2)
	# Đèn chập chờn rồi tắt hẳn
	for v in [0.8, 0.1, 0.9, 0.25]:
		hud.flash.color = Color(0, 0, 0, v)
		await _wait(0.09)
	hud.flash.color = Color(0, 0, 0, 1)
	hud.box.visible = false
	sounds.heart.stop()
	sounds.train.stop()
	await _wait(1.3)
	hud.flash.color = Color(0.05, 0, 0.02, 0.3)
	if await _rescue_spirit(k):
		return
	sounds.scream.play()
	# Cô lao tới: ánh đèn lóe lên đúng một nhịp
	hud.flash.color = Color(0.1, 0, 0.02, 0.25)
	await create_tween().tween_property(ride, "near", 3.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).finished
	await _scare(k)

## Cô ấy bước vào toa, cửa đóng, cảnh chuyển vào trong toa tàu
func _step_inside(g: Girl) -> Girl:
	sounds.heart.stop()
	hud.say("", "Cô bước vào toa...")
	g.set_focus(true)
	var t := create_tween().set_parallel()
	t.tween_property(g, "scale", Vector2(1.5, 1.5), 1.1)
	t.tween_property(g, "position:y", 860.0, 1.1)
	t.tween_property(g, "modulate:a", 0.0, 0.35).set_delay(0.8)
	await t.finished
	sounds.door.play()
	await view.move_door(false)
	await hud.fade(1.0, 0.4)
	view.visible = false
	ride.show_scene("car")
	ride.visible = true
	ride.speed = 2.0
	var k := ride.welcome(g.id)
	if g.id == "eleanor" and not aboard.is_empty():
		if aboard.size() == TICKET_CAST.size():
			ride.passenger_layer.hide()
		else:
			_start_tickets()
	if g.id == "agnes":
		ride.set_ritual_focus(true)
		create_tween().tween_property(ride, "near", 1.22, 1.35).set_trans(Tween.TRANS_SINE)
	k.clues = g.clues
	sounds.train.volume_db = -30
	sounds.train.play()
	create_tween().tween_property(sounds.train, "volume_db", -8.0, 4.0)
	create_tween().tween_property(ride, "speed", 12.0, 6.0)
	hud.say("", "Cửa đóng lại. Tàu bắt đầu lăn bánh.")
	await hud.fade(0.0, 0.6)
	await _wait(0.8)
	return k

func _defense(target: String) -> Array[String]:
	return StoryDefense.resolve(target, aboard, skill, amelia_used, charm, tuyet_roll, amelia_roll)

func _purify() -> void:
	amelia_used = true
	sounds.chime.play()
	hud.cut_in(preload("res://assets/characters/amelia/purify.webp"))
	await _speak("Amelia", "Cẩn thận! Đứng sau tôi!")
	await hud.cut_out()
	await create_tween().tween_property(hud.flash, "color", Color(1.0, 0.95, 0.74, 0.92), 0.45).finished
	await create_tween().tween_property(hud.flash, "color", Color(1.0, 0.98, 0.86, 0.0), 0.75).finished

func _amelia_after() -> void:
	hud.cut_in(preload("res://assets/characters/amelia/welcome.webp"))
	await _speak("Amelia", "Ổn rồi… Anh có bị thương ở đâu không?")
	await hud.cut_out()

func _calm_spirit(g: Girl) -> void:
	_play_zither(-5.0)
	hud.cut_in(preload("res://assets/characters/tuyet/seated.webp"))
	await _speak("Mộ Dung Tuyết", "Khoan đã… Để ta thử một khúc nhạc.")
	await hud.cut_out()
	await _speak("Mộ Dung Tuyết", "Cô nương… Người mà cô đang đợi, hẳn cũng không muốn nhìn thấy cô như thế này.")
	if g.id == "hy":
		create_tween().tween_property(ride, "near", 0.55, 1.2)
		await g.become("cry", 1.2)
		await _speak("Hỷ Nương", "Khúc nhạc này… Ngày ấy… chàng cũng từng đàn cho thiếp nghe…")
		await _speak("Mộ Dung Tuyết", "Nếu đã mệt rồi, hãy nghỉ ngơi một lát đi.")
	else:
		await g._slide("morph", 1.0, 0.0, 0.9)
	await create_tween().tween_property(g, "modulate:a", 0.0, 1.6).finished
	await _speak("Mộ Dung Tuyết", "Mong rằng ở nơi ấy… cô có thể gặp lại người mình thương.")
	sounds.zither.stop()

# Giải quyết một lần, cả khi ở ga (Sadako, Bạch Linh) và khi đã vào toa.
func _rescue_spirit(g: Girl) -> bool:
	var actions := _defense(g.id)
	var result: String = actions.back()
	if result == "calm":
		await _calm_spirit(g)
	elif result == "sword":
		await _seal_and_strike(g)
		if view.visible:
			await _driven_off(g)
			return true
		hud.say("", GameData.HONG_SAVED)
		await g.banish()
		await _wait(3.0)
	else:
		if "seal" in actions:
			await _try_seal(g)
		if result == "death":
			return false
		if result == "purify":
			await _purify()
			await g.banish()
			await _amelia_after()
		elif view.visible:
			await _charm_blocks(g)
			return true
		else:
			await _use_charm_in_car()
			await g.banish()
	if view.visible:
		await view.move_door(false)
		_train_rolls()
		await hud.fade(1.0, 0.5)
		_next_stop()
	else:
		await hud.fade(1.0, 0.5)
		_leave_car()
	return true

func _seal_and_strike(g: Girl) -> void:
	await _dao_cast()
	hud.say("", "Lá bùa của Thanh Dao bay vút tới, ghim chặt tà linh tại chỗ!", true)
	await g.seal(true)
	await _wait(1.6)
	await _hong_strikes(g)

func _use_charm_in_car() -> void:
	_set_charm(false)
	sounds.chime.play()
	hud.say("", GameData.CHARM_USED)
	await hud.show_gift(0.3)
	await _wait(1.1)
	await hud.hide_gift(true)

func _dao_cast() -> void:
	sounds.chime.play()
	hud.cut_in(preload("res://assets/characters/dao/seal.webp"))
	await _wait(1.55)
	await hud.cut_out()

## Lá bùa của Thanh Dao giữ quái vật bất động vài giây, rồi cháy hết
func _try_seal(g: Girl) -> void:
	if skill != "seal":
		return
	await _dao_cast()
	hud.say("", "Lá bùa của Thanh Dao bay vút tới, ghim chặt tà linh tại chỗ!", true)
	await g.seal()
	hud.say("", "Lá bùa cháy rụi... tà linh cử động trở lại!")
	await _wait(1.3)
	hud.box.visible = false

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

## Khúc đàn của Mộ Dung Tuyết
func _play_zither(db: float) -> void:
	sounds.zither.volume_db = db
	sounds.zither.play()


func _board(g: Girl) -> void:
	if g.id == "tuyet":
		if _intro_volume:
			_intro_volume.kill()
		create_tween().tween_property(sounds.zither, "volume_db", -45.0, 0.6)
	g.state = "aboard"
	g.set_focus(true)
	sounds.chime.play()
	var lines: Array = GameData.BOARD_LINES[g.id]
	if g.id == "hong":
		g.stop_smiling()
	if g.id in ["tuyet", "yuki"]:
		g.express("")
	if g.id == "amelia":
		g.express("welcome")
	if g.id == "victoria":
		g.express("smile")
	for i in lines.size():
		if i > 0:
			await _wait(3.2)
		hud.say(GameData.REAL_NAMES[g.id], "“%s”" % lines[i])
	if g.id in ["hong", "tuyet", "victoria", "yuki", "amelia"]:
		await _wait(2.4)
	if g.id == "dao":
		g.smile(0.4)
		await _wait(2.6)
	# Bước lại gần cửa rồi vào toa
	var t := create_tween().set_parallel()
	t.tween_property(g, "scale", Vector2(1.5, 1.5), 1.1)
	t.tween_property(g, "position:y", 860.0, 1.1)
	t.tween_property(g, "modulate:a", 0.0, 0.35).set_delay(0.8)
	await t.finished
	ride.add_passenger(g.id)
	aboard.append(g.id)
	_status()
	await get_tree().create_timer(0.3).timeout

func _leave() -> void:
	talk_id += 1
	phase = "leaving"
	sounds.heart.stop()
	hud.show_choices(false)
	view.target = 0.0
	var humans := 0
	var monsters := 0
	for g in girls:
		if g.state == "waiting":
			g.set_focus(true)
			if g.id == "kuchi":
				await _kuchi_left(g)
				return
			if g.id == "hy":
				await _hy_left(g)
				return
			if g.id == "agnes":
				await _agnes_left(g)
				return
			if g.id == "eleanor":
				await _eleanor_left(g)
				return
			if g.id == "evelyn":
				await _eve_left(g)
				return
			if g.is_monster:
				monsters += 1
				if GameData.STORY_REFUSE.has(g.id):
					await _speak(GameData.NAMES[g.id], GameData.STORY_REFUSE[g.id])
				if g.id == "bach":
					_bach_shows(g)
				else:
					g.reveal()
			else:
				humans += 1
				if g.id in ["tuyet", "yuki"]:
					g.express("sad")
				if g.id == "tuyet" and not sounds.zither.playing:
					_play_zither(-9.0)
				elif g.id == "dao":
					g.nod()
	left_behind += humans
	var msg := "Tàu rời ga."
	if monsters > 0 and humans > 0:
		msg = "Tàu rời ga. Có kẻ ngoài kia đã lộ nguyên hình... nhưng bạn cũng đã bỏ lại %d người thật." % humans
	elif monsters > 0:
		msg = "Tàu rời ga. Ngoài sân ga, một hình thù quỷ dị nhìn theo bạn. Bạn đã đúng."
	elif humans > 0:
		msg = GameData.LEFT_LINES.get(girls[0].id, "Tàu rời ga. Cô gái òa khóc nhìn theo. Bạn đã bỏ lại %d người thật." % humans)
	if monsters == 0 and humans > 0 and GameData.LEFT_SAYS.has(girls[0].id):
		girls[0].express("")
		for l in GameData.LEFT_SAYS[girls[0].id]:
			hud.say(GameData.NAMES[girls[0].id], "“%s”" % l)
			await _wait(maxf(3.0, 1.4 + l.length() * 0.04))
		msg = GameData.LEFT_LINES.get(girls[0].id, "Tàu rời ga. Cô ấy quay lưng, lặng lẽ bước vào bóng đêm.")
	hud.say("", msg)
	await get_tree().create_timer(2.6).timeout
	_train_rolls()
	await hud.fade(1.0, 0.6)
	_next_stop()

## Bạch Linh bị bỏ lại: mọc tai và đuôi hồ ly, rồi hiện nguyên hình quỷ
func _bach_shows(g: Girl) -> void:
	await g.become("fox", 1.0)
	await _wait(0.5)
	g.become("monster", 0.9)

func _train_rolls() -> void:
	sounds.train.volume_db = -40
	sounds.train.play()
	create_tween().tween_property(sounds.train, "volume_db", 0.0, 2.5)

func _next_stop() -> void:
	if "tuyet" in GameData.STOPS[stop].girls:
		sounds.zither.stop()
		sounds.ambient.volume_db = 0.0
	hud.portrait.visible = false
	view.visible = false
	ride.show_scene("car")
	ride.visible = true
	ride.speed = 5.0
	ended_in = GameData.STOPS[stop].get("dawn", GameData.STOPS[stop].get("day", "dawn"))
	stop += 1
	if stop < GameData.STOPS.size():
		hud.fade(0.0, 0.8)
		_travel()
	else:
		_dawn()

## Bị từ chối: cô ấy lộ nguyên hình qua cửa kính, đứng nhìn theo, và vẫn ở nguyên chỗ cũ khi người chơi ngoái lại
func _kuchi_left(g: Girl) -> void:
	hud.say(GameData.NAMES[g.id], "“%s”" % GameData.KUCHI_REFUSED)
	await _wait(3.0)
	# Biến hình ngay sau lớp kính, giống Sadako ở chặng 2
	hud.say("", "Tàu rời ga. Ngoài sân ga, một hình thù quỷ dị nhìn theo bạn. Bạn đã đúng.")
	_train_rolls()
	await g.turn_monster(1.2)
	await _wait(2.4)
	await hud.fade(1.0, 0.5)
	view.look_back(g)
	hud.say("", "Bạn nhìn lại qua cửa sổ. Cô vẫn đứng nguyên tại vị trí cũ.")
	await hud.fade(0.0, 0.6)
	await _wait(4.2)
	await hud.fade(1.0, 0.6)
	_next_stop()

## Đoạn kết: đêm đã qua, trời sáng ngoài cửa sổ
func _dawn() -> void:
	phase = "dawn"
	_clear_girls()
	hud.box.visible = false
	ride.show_scene(ended_in)
	create_tween().tween_property(ride, "speed", 9.0, 2.0)
	create_tween().tween_property(sounds.ambient, "volume_db", -24.0, 2.0)
	await get_tree().create_timer(0.5).timeout
	await hud.fade(0.0, 2.0)
	hud.say("", "Đêm đã qua. Những tia nắng đầu tiên lọt qua cửa kính." if ended_in != "dawn" else "Mưa đã tạnh. Những tia nắng đầu tiên lọt qua cửa kính.")
	await get_tree().create_timer(3.5).timeout
	phase = "end"
	hud.show_card("Trời sáng rồi", "Bạn đã sống sót qua đêm nay.\nĐã cứu: %d người.   Bỏ lại: %d người." % [aboard.size(), left_behind], "Đi chuyến nữa", 0.5, true)

# --- Quái vật lao tới -----------------------------------------------------

func _attack(g: Girl) -> void:
	sounds.heart.stop()
	hud.box.visible = false
	view.focus_on(g)
	view.target = 0.85
	if g.id == "shiro":
		await g.transform_slowly()
	elif g.id == "bach":
		# Nháy mắt lần cuối rồi hiện nguyên hình hồ ly
		await _wait(0.6)
		await g.wink()
		await _wait(0.5)
		await g.become("fox", 1.5)
		await _wait(1.0)
		await g.become("monster", 1.0)
		await _wait(0.7)
	else:
		for i in 3:
			hud.flash.color = Color(0, 0, 0, 0.85)
			await get_tree().create_timer(0.07).timeout
			hud.flash.color = Color(0, 0, 0, 0)
			if i == 0:
				g.reveal()
			await get_tree().create_timer(0.12).timeout
		await get_tree().create_timer(0.35).timeout
	if await _rescue_spirit(g):
		return
	sounds.scream.play()
	view.shake = 1.0
	# Lao thẳng về phía camera: phóng to quanh khuôn mặt
	var face := Vector2(g.position.x, g.position.y - g.height * 0.88)
	var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_method(func(k: float):
		g.scale = Vector2(k, k)
		g.position = face + Vector2(0, g.height * 0.88) * k + Vector2(0, 40) * (k - 1.0) / 3.5
	, 1.0, 4.5, 0.42)
	await t.finished
	await _scare(g)

## Diệp Hồng đứng dậy, rút kiếm và chém tà linh bị thương
func _hong_strikes(g: Girl) -> void:
	hud.say("Thanh Dao", "“Diệp Hồng! Ngay bây giờ!”")
	hud.cut_in(load("res://assets/characters/hong/strike.png"))
	await _wait(1.7)
	hud.say(GameData.NAMES.hong, "“%s”" % GameData.HONG_LINE)
	await _wait(2.6)
	hud.box.visible = false
	await hud.cut_out()
	await _wait(0.3)
	sounds.slash.play()
	if view.visible:
		view.slash(g)
	else:
		ride.slash(g)
	await _wait(0.12)
	hud.flash.color = Color(1.0, 0.85, 0.85, 0.6)
	create_tween().tween_property(hud.flash, "color", Color(0.6, 0, 0.05, 0), 0.4)
	view.shake = 0.7
	create_tween().tween_property(view, "shake", 0.0, 0.5)
	await g.wounded()
	await _wait(0.7)

func _set_charm(on: bool) -> void:
	charm = on
	hud.charm.visible = on

## Bùa Hồng Hỷ tự phát sáng, chặn một đòn chí mạng rồi biến mất
func _charm_blocks(g: Girl) -> void:
	sounds.scream.play()
	view.shake = 0.6
	var face := Vector2(g.position.x, g.position.y - g.height * 0.88)
	var t := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_method(func(k: float):
		g.scale = Vector2(k, k)
		g.position = face + Vector2(0, g.height * 0.88) * k
	, 1.0, 1.9, 0.3)
	await t.finished
	view.shake = 0.0
	sounds.chime.play()
	hud.say("", GameData.CHARM_USED)
	_set_charm(false)
	await hud.show_gift(0.3)
	await _wait(1.1)
	hud.flash.color = Color(1.0, 0.8, 0.5, 0.75)
	create_tween().tween_property(hud.flash, "color", Color(0.8, 0.1, 0.05, 0), 0.7)
	hud.hide_gift(true)
	var b := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	b.tween_property(g, "scale", Vector2.ONE * 0.9, 0.5)
	b.tween_property(g, "position", Vector2(640, StationView.FEET_Y), 0.5)
	await g.wounded(false)  # dài hơn lúc bị hất lùi
	hud.say("", "Quái vật bị hất văng, gào lên rồi tan vào bóng đêm. Bùa Hồng Hỷ cũng hóa thành tro.")
	await g.banish()
	g.state = "gone"
	g.visible = false
	view.target = 0.0
	await _wait(2.6)
	sounds.door.play()
	await view.move_door(false)
	hud.say("", "Cửa đóng lại. Tàu rời ga, bạn vẫn còn sống.")
	_train_rolls()
	await _wait(2.6)
	await hud.fade(1.0, 0.6)
	_next_stop()

# --- Hỷ Nương ---------------------------------------------------------------

func _speak(who: String, text: String) -> void:
	hud.say(who, "“%s”" % text)
	await _wait(1.4 + text.length() * 0.04)

func _hy_aboard(g: Girl) -> void:
	var who: String = GameData.NAMES.hy
	g.express("smile")
	for l in GameData.HY_WELCOME:
		await _speak(who, l)
	var k: Girl = await _step_inside(g)
	hud.say("", "Toa tàu chìm vào im lặng.")
	await _wait(2.4)
	await _speak(who, GameData.HY_SIT)
	await create_tween().tween_property(ride, "near", 1.0, 2.2).set_trans(Tween.TRANS_SINE).finished
	for l in GameData.HY_OPENING:
		await _speak(who, l)
	var right := 0
	for q in GameData.HY_QUIZ:
		k.express("")
		hud.say(who, "“%s”" % q.ask)
		var list := []
		for i in 3:
			list.append(["%s. %s" % ["ABC"[i], q.choices[i]]])
		hud.show_answers(list)
		phase = "quiz"
		var i: int = await chosen
		if i == q.right:
			right += 1
			k.express("smile")
			await _speak(who, q.good)
		else:
			k.express("cry")
			if q.bad == "":
				hud.say("", "Hỷ Nương im lặng nhìn bạn rất lâu.")
				await _wait(2.6)
			else:
				await _speak(who, q.bad)
	if right >= GameData.HY_PASS:
		await _hy_gift(k)
	elif right <= 1:
		k.express("cry")
		hud.say("", "Hỷ Nương cúi đầu, nước mắt lặng lẽ rơi.")
		await _wait(1.5)
		await _hy_attacks(k)
	else:
		k.express("cry")
		hud.say("", "Hỷ Nương cúi đầu, lặng lẽ lau nước mắt. Cô không hỏi thêm gì nữa.")
		await _wait(3.4)
		await _hy_fades(k, "Khi bạn ngoảnh lại, chỗ cô đứng đã trống không.")

func _hy_gift(k: Girl) -> void:
	var who: String = GameData.NAMES.hy
	hud.say("", "Hỷ Nương mỉm cười, bình tĩnh trở lại.")
	k.express("smile")
	await _wait(2.2)
	for l in GameData.HY_CALM:
		await _speak(who, l)
	hud.say("", "Cô tháo một chiếc túi gấm đỏ bên hông, đặt vào tay bạn.")
	sounds.chime.play()
	await hud.show_gift()
	await _wait(1.8)
	await _speak(who, GameData.HY_GIFT)
	hud.say("", GameData.CHARM_GOT)
	await _wait(4.2)
	await hud.hide_gift()
	_set_charm(true)
	await _hy_fades(k, "Hỷ Nương cúi chào, rồi tan dần trong ánh đèn vàng.")

func _hy_fades(k: Girl, text: String) -> void:
	hud.say("", text)
	await create_tween().tween_property(k, "modulate:a", 0.0, 2.2).finished
	await _wait(1.6)
	await hud.fade(1.0, 0.5)
	_leave_car()

## Từ cảnh trong toa đi tiếp tới ga sau
func _leave_car() -> void:
	ride.dismiss()
	ride.set_ritual_focus(false)
	sounds.train.volume_db = 0.0
	_next_stop()

## Sai ít nhất hai câu: đèn tắt, cô ngẩng mặt lên rồi lao tới
func _hy_attacks(k: Girl) -> void:
	await _wait(0.4)
	await _speak(GameData.NAMES.hy, GameData.HY_WRONG)
	for v in [0.8, 0.1, 0.9, 0.25]:
		hud.flash.color = Color(0, 0, 0, v)
		await _wait(0.09)
	hud.flash.color = Color(0, 0, 0, 1)
	hud.box.visible = false
	sounds.train.volume_db = -24.0
	k.turn_monster(0.05)
	await _wait(1.3)
	sounds.heart.volume_db = -4
	sounds.heart.play()
	create_tween().tween_property(hud.flash, "color", Color(0.03, 0, 0.02, 0.28), 0.9)
	hud.say("", "Cô ngẩng mặt lên, nở một nụ cười méo mó...")
	create_tween().tween_property(ride, "near", 1.2, 2.4)
	await _wait(2.6)
	sounds.heart.stop()
	hud.box.visible = false
	if await _rescue_spirit(k):
		return
	sounds.train.stop()
	sounds.scream.play()
	hud.flash.color = Color(0.1, 0, 0.02, 0.25)
	await create_tween().tween_property(ride, "near", 3.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).finished
	await _scare(k)

## Bị từ chối: cô chúc bình an rồi đứng lại dưới dãy đèn lồng
func _hy_left(g: Girl) -> void:
	g.express("cry")
	for l in GameData.HY_REFUSED:
		await _speak(GameData.NAMES.hy, l)
	hud.say("", "Tàu rời ga. Cô dâu vẫn đứng đó, tiếp tục chờ một người không đến.")
	_train_rolls()
	await _wait(3.2)
	await hud.fade(1.0, 0.6)
	_next_stop()

# --- Ga Thánh Đường ----------------------------------------------------------

func _agnes_left(g: Girl) -> void:
	await g.express("")
	await _speak("Agnes", "Anh cũng giống như bọn họ... Luôn sợ hãi những điều mình không hiểu.")
	await _speak("Agnes", "Thôi được. Ngài sẽ tìm một người khác.")
	_train_rolls()
	await hud.fade(1.0, 0.8)
	_next_stop()

func _agnes_aboard(g: Girl) -> void:
	var nun := await _step_inside(g)
	await nun.express("smile")
	await _speak("Agnes", "Cảm ơn anh. Cuối cùng tôi cũng tìm được một người tự nguyện mở cửa.")
	await nun.express("pray")
	await _speak("Agnes", "Thưa ngài... con đã giữ lời hứa.")
	sounds.train.volume_db = -24.0
	for alpha in [0.5, 0.1, 0.65, 0.2]:
		hud.flash.color = Color(0.04, 0, 0, alpha)
		await _wait(0.12)
	await _speak("Agnes", "Xin hãy đón nhận lễ vật mà con dâng lên.")
	await nun.express("")
	create_tween().tween_property(ride, "near", 0.92, 1.2).set_trans(Tween.TRANS_SINE)
	await nun.become("reveal", 1.2)
	await _speak("Agnes", "Ngài thực sự đã đến!")
	create_tween().tween_property(ride, "near", 1.04, 0.75)
	await nun.become("summon", 0.75)
	await _speak("Agnes", "Đừng sợ. Được trở thành lễ vật của ngài là một vinh dự.")
	hud.box.visible = false
	# Chỉ thực thể này được phong ấn. Không thêm nữ tu vào danh sách cứu hộ.
	ride.dismiss()
	var demon := ride.welcome("agnes_demon")
	ride.near = 0.42
	demon.modulate.a = 0.0
	sounds.scream.play()
	var rush := create_tween().set_parallel()
	rush.tween_property(demon, "modulate:a", 1.0, 0.22)
	rush.tween_property(ride, "near", 0.74, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await rush.finished
	var actions := _defense(demon.id)
	var outcome: String = actions.back()
	if outcome == "sword":
		await _seal_and_strike(demon)
	else:
		if "seal" in actions:
			await _try_seal(demon)
		if outcome == "death":
			sounds.train.stop()
			await create_tween().tween_property(ride, "near", 1.8, 0.35).finished
			hud.flash.color = Color.BLACK
			phase = "over"
			hud.show_card("Bạn đã bị hiến tế", "Agnes là con người. Cô cần chính bạn mở cửa để hoàn thành nghi thức.\nHãy chú ý đến người đi cùng cô và những người mất tích sau buổi lễ.", "Chơi lại ga này", 0.8)
			return
		if outcome == "purify":
			await _purify()
		else:
			await _use_charm_in_car()
	await _agnes_fade(demon, outcome == "purify")

func _agnes_fade(demon: Girl, purified: bool) -> void:
	var retreat := create_tween().set_parallel()
	retreat.tween_property(ride, "near", 0.55, 0.6)
	retreat.tween_property(demon, "modulate:a", 0.0, 0.6)
	await retreat.finished
	ride.dismiss()
	var nun := ride.welcome("agnes")
	nun.modulate.a = 0.0
	ride.near = 1.21
	await nun.become("fade", 0.01)
	create_tween().tween_property(ride, "near", 1.52, 3.0).set_trans(Tween.TRANS_SINE)
	await create_tween().tween_property(nun, "modulate:a", 1.0, 0.45).finished
	hud.say("Agnes", "“Ngài…? Con đã làm đúng lời ngài dặn mà…”")
	await _wait(3.0)
	await create_tween().tween_property(nun, "modulate", Color(0.06, 0.04, 0.05, 0), 1.6).finished
	if purified:
		await _amelia_after()
	await hud.fade(1.0, 0.6)
	_leave_car()

# --- Eleanor ---

# Quyền soát vé không áp dụng cho người vẫn đang giữ cửa.
func _eleanor_left(g: Girl) -> void:
	await g.express("")
	await _speak("Eleanor", "Ra vậy… Anh vẫn muốn tiếp tục công việc này sao?")
	await _speak("Eleanor", "Được thôi. Tôi sẽ đợi chuyến sau.")
	_train_rolls()
	hud.say("", "Tàu rời ga. Kim đồng hồ trong tay Eleanor vẫn chỉ đúng giờ tàu đến.")
	await _wait(3.1)
	await hud.fade(1.0, 0.6)
	_next_stop()

# Thứ tự ô trong ảnh gốc, độc lập với thứ tự lên tàu.
const TICKET_CAST := ["amelia", "victoria", "tuyet", "yuki", "hong", "dao"]
var ticket_scene: ColorRect
var ticket_faces := {}

func _start_tickets() -> void:
	ticket_scene = ColorRect.new()
	ticket_scene.color = Color(0.025, 0.015, 0.045, 0.62)
	hud.root.add_child(ticket_scene)
	hud.root.move_child(ticket_scene, 0)
	ticket_scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ride.passenger_layer.hide()
	ride.guest.hide()
	if aboard.size() == TICKET_CAST.size():
		var art := TextureRect.new()
		art.texture = preload("res://assets/scenery/ticket_check.webp")
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ticket_scene.add_child(art)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_show_ticket_guest(aboard[0])

# Toa ít khách: dùng một khung ảnh riêng cho người đang được soát vé.
func _show_ticket_guest(id: String) -> void:
	var art: TextureRect
	if ticket_faces.is_empty():
		art = TextureRect.new()
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ticket_scene.add_child(art)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.offset_top = 58
		art.offset_bottom = -148
	else:
		art = ticket_faces.values()[0]
		ticket_faces.clear()
		art.modulate.a = 0.0
		create_tween().tween_property(art, "modulate:a", 1.0, 0.3)
	art.texture = load("res://assets/tickets/%s.webp" % id)
	ticket_faces[id] = art

func _show_ticket_faces() -> void:
	# Cắt bằng khung nhìn để cả Godot và bản Canvas web dùng cùng tấm ảnh.
	for id in TICKET_CAST:
		if not aboard.has(id):
			continue
		var frame := Control.new()
		frame.clip_contents = true
		ticket_scene.add_child(frame)
		ticket_faces[id] = frame
		var art := TextureRect.new()
		art.texture = preload("res://assets/scenery/ticket_faces.webp")
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.add_child(art)
		var cell := TICKET_CAST.find(id)
		art.set_anchor(SIDE_LEFT, -float(cell % 3))
		art.set_anchor(SIDE_RIGHT, 3.0 - float(cell % 3))
		art.set_anchor(SIDE_TOP, -floorf(cell / 3.0))
		art.set_anchor(SIDE_BOTTOM, 2.0 - floorf(cell / 3.0))
	ticket_scene.resized.connect(_layout_ticket_faces)
	_layout_ticket_faces()

func _layout_ticket_faces() -> void:
	var area := ticket_scene.size - Vector2(48, 210)
	var cols := mini(3, aboard.size())
	var rows := ceili(float(aboard.size()) / cols)
	var w := minf(area.x / cols, area.y / (1.5 * rows))
	var i := 0
	for frame in ticket_faces.values():
		var row := floori(float(i) / cols)
		var n := mini(cols, aboard.size() - row * cols)
		frame.size = Vector2(w, 1.5 * w)
		frame.position = Vector2((ticket_scene.size.x - n * w) / 2 + (i % cols) * w,
				64 + (area.y - rows * frame.size.y) / 2 + row * frame.size.y)
		i += 1

func _eleanor_aboard(g: Girl) -> void:
	await g.express("")
	await _speak("Eleanor", "Cảm ơn anh. Để tôi kiểm tra vé của mọi người một chút nhé.")
	var k: Girl = await _step_inside(g)
	await k.express("punch")
	if aboard.size() == TICKET_CAST.size():
		hud.box.hide()
		await create_tween().tween_property(ride, "near", 1.32, 1.25).set_trans(Tween.TRANS_SINE).finished
		await _wait(0.45)
		await hud.fade(1.0, 0.3)
		_start_tickets()
		ride.near = 1.0
		await hud.fade(0.0, 0.35)
		await _wait(2.0)
	# Chỉ ẩn khách trong cảnh này. Giữ nguyên danh sách và kỹ năng để phục hồi.
	for i in ride.people.size():
		var passenger := ride.people[i]
		var id := aboard[i]
		if i > 0 and aboard.size() < TICKET_CAST.size():
			_show_ticket_guest(id)
		await _speak(GameData.REAL_NAMES[id], GameData.TICKET_LINES[id])
		if id == "yuki":
			await _speak("Eleanor", "Không sao, tôi vẫn giữ nó giúp cô mà.")
		elif id == "hong":
			await _speak("Eleanor", "Xin quý khách giữ trật tự.")
		elif id == "victoria":
			await _speak("Eleanor", "Đó là trách nhiệm của một người soát vé.")
		if ticket_faces.is_empty():
			await _wait(0.7)
			var art := ticket_scene.get_child(0)
			await create_tween().tween_property(art, "modulate:a", 0.0, 0.35).finished
			art.queue_free()
			_show_ticket_faces()
			await _wait(0.85)
		sounds.ticket.play()
		create_tween().tween_property(ticket_faces[id], "modulate:a", 0.0, 0.65)
		passenger.hide()
		hud.saved.text = "Hành khách: %d" % (ride.people.size() - i - 1)
		hud.say("", "Tách. %s biến mất." % GameData.REAL_NAMES[id])
		await _wait(1.5)
	if ticket_scene:
		hud.box.hide()
		k.show()
		k.modulate.a = 0.0
		ride.passenger_layer.show()
		create_tween().tween_property(k, "modulate:a", 1.0, 0.45)
		await create_tween().tween_property(ticket_scene, "modulate:a", 0.0, 0.45).finished
		ticket_scene.hide()
		ticket_scene.queue_free()
		ticket_scene = null
		ticket_faces.clear()
	await create_tween().tween_property(ride, "near", 1.10, 1.1).finished
	if not aboard.is_empty():
		await _speak("Eleanor", "Chỉ còn lại anh thôi.")
		await _speak("Bạn", "Những người khác đâu rồi?")
		await _speak("Eleanor", "Họ đã kết thúc hành trình của mình.")
	hud.say("", "Eleanor lấy ra một tấm vé mang tên bạn.")
	await _wait(2.2)
	hud.say("Eleanor", "“Anh cũng đã vất vả nhiều rồi. Phần đường còn lại cứ để tôi lo liệu.”")
	hud.show_answers(GameData.HANDOVER)
	phase = "quiz"
	var answer: int = await chosen
	await _speak("Bạn", GameData.HANDOVER[answer][0])
	if answer == 2:
		await k.express("serious")
		await _speak("Eleanor", "Anh… vẫn muốn tiếp tục sao?")
		await _speak("Bạn", "Tôi vẫn đang làm nhiệm vụ.")
		await _speak("Eleanor", "Xem ra anh vẫn còn nhớ quy định của đoàn tàu.")
		await _speak("Eleanor", "Vậy thì… Chúc anh hoàn thành tốt công việc của mình.")
		await hud.fade(1.0, 0.6)
		ride.dismiss()
		ride.set_ritual_focus(false)
		_status()
		hud.say("", "Eleanor cất kìm và rời toa. Mọi người đã trở lại chỗ cũ, chẳng ai nhớ chuyện vừa rồi." if not aboard.is_empty() else "Eleanor cất kìm và rời toa. Tấm vé trên tay cô vẫn còn nguyên.")
		await hud.fade(0.0, 0.6)
		await _wait(3.2)
		await hud.fade(1.0, 0.6)
		_next_stop()
		return
	await _speak("Eleanor", "Vâng. Tôi xin tiếp nhận công việc của anh." if answer == 0 else "Tất nhiên rồi. Xin mời hành khách xuất trình vé.")
	sounds.ticket.play()
	await _wait(0.45)
	await k.express("bow")
	await _speak("Eleanor", "Cảm ơn anh vì đã thay tôi trông coi chuyến tàu.")
	await _speak("Eleanor", "Chúc anh có một giấc ngủ ngon.")
	await hud.fade(1.0, 1.8)
	sounds.train.stop()
	hud.show_card("BAD ENDING — Người thay ca", "Chuyến tàu vẫn tiếp tục.\nChỉ có người giữ cửa đã thay đổi.", "Chơi lại ga này", 1.0)
	phase = "over"

# --- Evelyn ------------------------------------------------------------------

## Cô ta lên tàu, trò chuyện, đèn chớp tắt rồi ra tay. Không phải tà linh nên bùa không giữ được
func _eve_aboard(g: Girl) -> void:
	var who: String = GameData.NAMES.evelyn
	g.express("smile")
	await _speak(who, GameData.EVE_WELCOME)
	var k: Girl = await _step_inside(g)
	k.express("smile", 0.01)
	await create_tween().tween_property(ride, "near", 1.0, 2.6).set_trans(Tween.TRANS_SINE).finished
	for i in GameData.EVE_ABOARD.size():
		if i == 1:
			k.express("")
		await _speak(who, GameData.EVE_ABOARD[i])
	k.express("smile")
	sounds.heart.volume_db = -6
	sounds.heart.play()
	create_tween().tween_property(sounds.train, "volume_db", -22.0, 2.0)
	hud.say("", "Đèn trong toa chớp tắt. Evelyn tiến lại gần.")
	create_tween().tween_property(ride, "near", 1.25, 2.6).set_trans(Tween.TRANS_SINE)
	for v in [0.75, 0.05, 0.85, 0.1, 0.6, 0.0, 0.9, 0.2]:
		hud.flash.color = Color(0, 0, 0, v)
		await _wait(0.13)
	hud.flash.color = Color(0, 0, 0, 1)
	k.turn_monster(0.05)
	await _wait(0.9)
	for v in [0.3, 0.95, 0.15]:
		hud.flash.color = Color(0.04, 0, 0.02, v)
		await _wait(0.1)
	await _speak(who, "Thật đáng tiếc…")
	await _speak(who, GameData.EVE_LAST)
	hud.say("", "Trong tay cô là một khẩu súng.")
	await _wait(2.0)
	if skill == "seal":
		await _seal_fails(k)
	if "victoria" in aboard:
		await _speak("Victoria", "Cẩn thận!")
	elif "yuki" in aboard:
		await _speak("Yuki", "Anh ơi! Cẩn thận!")
	sounds.heart.stop()
	hud.box.visible = false
	hud.flash.color = Color(0, 0, 0, 1)
	await _wait(0.5)
	sounds.gunshot.play()
	if charm:
		await _eve_blocked(k)
		return
	sounds.train.stop()
	hud.flash.color = Color(1.0, 0.93, 0.8, 0.9)
	await _wait(0.07)
	await _scare(k)

## Lá bùa bay tới nhưng chỉ trượt khỏi người cô ta rồi rơi xuống
func _seal_fails(k: Girl) -> void:
	await _dao_cast()
	hud.say("", "Lá bùa của Thanh Dao bay vút tới...", true)
	await k.shrug_off()
	hud.say("Thanh Dao", "“Không có tác dụng... Cô ta là con người!”", true)
	await _wait(2.6)
	hud.portrait.visible = false

## Bùa Hồng Hỷ đỡ thay viên đạn; đèn sáng lại thì cô ta đã biến mất
func _eve_blocked(k: Girl) -> void:
	hud.flash.color = Color(1.0, 0.93, 0.8, 0.9)
	await _wait(0.08)
	hud.flash.color = Color(0, 0, 0, 0.55)
	hud.say("", GameData.CHARM_USED)
	_set_charm(false)
	await hud.show_gift(0.3)
	await _wait(1.3)
	hud.flash.color = Color(1.0, 0.8, 0.5, 0.75)
	hud.hide_gift(true)
	await _wait(0.15)
	hud.flash.color = Color(0, 0, 0, 1)
	k.visible = false
	sounds.door.play()
	await _wait(1.6)
	create_tween().tween_property(hud.flash, "color", Color(0, 0, 0, 0), 1.2)
	create_tween().tween_property(sounds.train, "volume_db", 0.0, 2.0)
	hud.say("", "Đèn sáng trở lại. Evelyn đã biến mất, bùa Hồng Hỷ hóa thành tro. Bạn vẫn còn sống.")
	await _wait(4.2)
	await hud.fade(1.0, 0.6)
	_leave_car()

## Bị từ chối: cô ta mỉm cười, rồi lộ bộ mặt thật qua lớp kính
func _eve_left(g: Girl) -> void:
	g.express("smile")
	await _speak("Evelyn", "Vậy sao… Thật đáng tiếc.")
	await _speak("Evelyn", "Tôi còn muốn trò chuyện với anh thêm một chút nữa cơ.")
	await _speak("Evelyn", "Chúc anh có một đêm bình an.")
	hud.say("", "Evelyn khẽ mỉm cười, đưa tay vào trong áo.")
	await _wait(2.6)
	hud.say("", "Tàu rời ga. Qua lớp kính, bạn thấy khẩu súng trong tay cô. Bạn đã đúng.")
	_train_rolls()
	await g.turn_monster(0.9)
	await _wait(3.4)
	await hud.fade(1.0, 0.6)
	_next_stop()

## Bùa giữ, kiếm chém: tà linh tan biến, người chơi sống sót và tàu chạy tiếp
func _driven_off(g: Girl) -> void:
	hud.say("", GameData.HONG_SAVED)
	await g.banish()
	g.state = "gone"
	g.visible = false
	view.target = 0.0
	await _wait(2.6)
	sounds.door.play()
	await view.move_door(false)
	hud.say("", "Thanh Dao thu bùa, Diệp Hồng tra kiếm vào vỏ. Tàu rời ga.")
	_train_rolls()
	await _wait(2.6)
	await hud.fade(1.0, 0.6)
	_next_stop()

func _scare(g: Girl) -> void:
	hud.flash.color = Color(0.12, 0, 0.02, 0.92)
	var own := "res://assets/characters/%s/scare.png" % g.id
	hud.scare.texture = load(own if ResourceLoader.exists(own) else "res://assets/characters/scare.png")
	hud.scare.visible = true
	hud.scare.pivot_offset = hud.root.size * 0.5
	hud.scare.scale = Vector2(0.7, 0.7)
	var z := create_tween()
	z.tween_property(hud.scare, "scale", Vector2(1.55, 1.55), 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	await z.finished
	view.shake = 0.0
	phase = "over"
	g.visible = false
	var why := []
	for c in g.clues:
		why.append(GameData.CLUE_TEXT[c])
	if ", ".join(why).length() > 75:
		why[-1] = "\n" + why[-1]
	var help := "\nLá bùa của Thanh Dao chỉ giữ được nó trong vài giây." if skill == "seal" else ""
	if g.id == "hy":
		help = "\nBạn đã trả lời sai ít nhất 2 trong 3 câu hỏi." + help
	if g.id == "evelyn":
		hud.show_card("Bạn đã bị sát hại", "Evelyn không phải ma quỷ. Cô ta là một kẻ sát nhân.\nDấu hiệu: %s." % ", ".join(why), "Chơi lại ga này", 0.8)
		return
	hud.show_card("Cô ấy đã tóm được bạn" if g.id in ["kuchi", "hy"] else "Bạn đã bị cắn", "%s là linh thể giả dạng.\nDấu hiệu: %s.%s" % [GameData.REAL_NAMES[g.id], ", ".join(why), help], "Chơi lại ga này", 0.8)

# --- Khung hình và điều khiển --------------------------------------------

func _status() -> void:
	hud.top.text = "Chặng %d / %d" % [mini(stop + 1, GameData.STOPS.size()), GameData.STOPS.size()]
	hud.saved.text = "Hành khách: %d" % aboard.size()

func _process(delta: float) -> void:
	# Nhìn cô gái kimono trắng đủ lâu thì cô ấy tự lên tiếng
	if phase == "observe" and picked and picked.id == "shiro" and hud.buttons.talk.visible and stare_line < GameData.SHIRO_STARE.size():
		# Đưa chuột (hoặc chạm) về phía cô ấy thì cô ấy từ từ ngẩng đầu
		if picked.bowed and stare > 2.0 and absf(view.screen_point(picked).x - get_viewport().get_mouse_position().x) < 90.0 * view.actors.scale.x:
			picked.raise_head()
		stare += delta
		if stare > GameData.STARE_TIME:
			stare = 0.0
			hud.say(GameData.NAMES[picked.id], "“%s”" % GameData.SHIRO_STARE[stare_line])
			stare_line += 1
	if OS.is_debug_build() and OS.has_feature("web"):
		_report()

func _unhandled_input(e: InputEvent) -> void:
	if phase in ["title", "over", "dawn", "end"]:
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed and phase == "observe":
				_click(e.position)
		elif e.pressed and phase == "observe":
			if e.button_index == MOUSE_BUTTON_WHEEL_UP:
				view.target = 1.0
				hud.buttons.wide.visible = hud.buttons.talk.visible
			elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				view.target = 0.0
				hud.buttons.wide.visible = false

func _click(at: Vector2) -> void:
	var best: Girl = null
	var gap := INF
	for g in girls:
		if g.state != "waiting":
			continue
		var p := view.screen_point(g)
		if absf(p.x - at.x) < gap:
			gap = absf(p.x - at.x)
			best = g
	var reach := 90.0 * view.actors.scale.x
	if best and gap < reach:
		_pick(best)
		stare = 0.0
		best.raise_head()

## Bắt đầu ở một chặng bất kỳ: bản xem thử đặt sẵn window.TLT_START = "stop=8&aboard=yuki",
## bản debug thì đọc từ địa chỉ trang (?stop=3&aboard=dao&skill=seal)
func _debug_param(n: String) -> String:
	var from := "location.search" if OS.is_debug_build() else "''"
	return str(JavaScriptBridge.eval("new URLSearchParams(window.TLT_START||%s).get('%s')||''" % [from, n]))

func _debug_start() -> void:
	if not OS.has_feature("web") or _debug_param("stop") == "":
		return
	_set_charm(_debug_param("charm") == "1")
	stop = int(_debug_param("stop"))
	for id in _debug_param("aboard").split(",", false):
		aboard.append(id)
		ride.add_passenger(id)

## Chỉ có trong bản debug: cho phép kiểm thử tự động đọc trạng thái.
func _report() -> void:
	Engine.time_scale = float(JavaScriptBridge.eval("window.tltSpeed||1"))
	var out := []
	for g in girls:
		out.append({"id": g.id, "monster": g.is_monster, "state": g.state, "clues": g.clues, "x": view.screen_point(g).x})
	var rects := {}
	for b in hud.buttons:
		if hud.buttons[b].is_visible_in_tree():
			var c: Vector2 = hud.buttons[b].get_global_rect().get_center()
			rects[b] = [c.x, c.y]
	if hud.cover.visible:
		var c: Vector2 = hud.card_button.get_global_rect().get_center()
		rects["card"] = [c.x, c.y]
		if hud.card_more.visible:
			c = hud.card_more.get_global_rect().get_center()
			rects["more"] = [c.x, c.y]
	JavaScriptBridge.eval("window.tlt=" + JSON.stringify({"phase": phase, "buttons": rects, "close": view.close, "box": hud.box.visible, "line": hud.line.text, "stop": stop, "aboard": aboard.size(), "skill": skill, "charm": charm, "warned": warned, "left": left_behind, "girls": out, "picked": picked.id if picked else "", "fps": Engine.get_frames_per_second()}))
