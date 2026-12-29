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
var ended_in := "dawn"  # cảnh trời sáng ở đoạn kết, theo vùng đất vừa đi qua
var talk_id := 0  # tăng lên để hủy câu thoại đang chờ

func _ready() -> void:
	randomize()
	add_child(ride)
	add_child(view)
	add_child(hud)
	hud.action.connect(_on_action)
	for n in ["train", "whistle", "door", "scream", "heart", "ambient", "chime"]:
		var p := AudioStreamPlayer.new()
		var st: AudioStreamWAV = load("res://assets/sounds/%s.wav" % n)
		if n in ["train", "ambient", "heart"]:
			st.loop_mode = AudioStreamWAV.LOOP_FORWARD
			st.loop_end = int(st.get_length() * st.mix_rate)
		p.stream = st
		add_child(p)
		sounds[n] = p
	ride.speed = 9.0
	hud.show_card("The Last Train", "Chuyến tàu cuối cùng\n\nĐưa đúng người lên tàu... hoặc đối mặt với cơn ác mộng.", "Bấm để bắt đầu", 0.5)

func _on_action(a: String) -> void:
	match phase:
		"title":
			if a == "card":
				sounds.ambient.play()
				sounds.train.play()
				hud.hide_card()
				_debug_start()
				_travel()
		"over":
			if a == "card":
				hud.hide_card()
				hud.scare.visible = false
				hud.flash.color = Color(0, 0, 0, 0)
				ride.dismiss()
				ride.visible = false
				ride.speed = 0.0
				sounds.train.stop()
				view.reset()
				view.visible = true
				_arrive()
		"end":
			if a == "card":
				ride.clear_people()
				ride.show_scene("car")
				aboard.clear()
				stop = 0
				left_behind = 0
				hud.hide_card()
				sounds.ambient.volume_db = 0.0
				_travel()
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

# --- Tàu chạy -------------------------------------------------------------

func _travel() -> void:
	phase = "travel"
	_status()
	hud.say("", _ride_line())
	var t := create_tween()
	t.tween_property(ride, "speed", 16.0, 2.0)
	await get_tree().create_timer(GameData.CAR_TIME).timeout
	await hud.fade(1.0, 0.35)
	var here: Dictionary = GameData.STOPS[stop]
	if here.has("day"):
		await _new_land(here)
	else:
		ride.show_scene(here.get("night", "night"))
		hud.say("", "Trời đổ mưa. Ngoài cửa kính chỉ còn vài ngọn đèn thưa thớt.")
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
	hud.say("", "Trời sáng dần. Tàu băng qua một vùng đất khác...")
	await hud.fade(0.0, 0.8)
	await _wait(4.0)
	await hud.fade(1.0, 0.5)
	ride.show_scene(here.night)
	hud.say("", "Màn đêm lại buông xuống. Những dãy đèn lồng hiện ra trong sương.")
	await hud.fade(0.0, 0.8)
	await _wait(3.0)
	sounds.chime.play()
	hud.say("Loa tàu", "“%s”" % (GameData.ANNOUNCE % here.name))
	await _wait(2.6)
	sounds.whistle.play()
	hud.say("", "Tiếng còi tàu vang dài trong đêm. Tàu đang chậm lại...")

func _ride_line() -> String:
	if stop == 0:
		return "Tàu đang lao đi trong đêm. Trong toa chỉ có một mình bạn."
	if aboard.is_empty():
		return "Tàu lại chạy tiếp. Toa tàu vẫn trống trơn, chỉ có tiếng bánh sắt."
	if aboard[-1] == "dao":
		return "Tàu lại chạy tiếp. Thanh Dao đứng lặng dưới ánh đèn, tay vẫn cầm kiếm."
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
		elif ids[i] == "bach":
			c = ["forgot", "fox", "red_eyes"]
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

func _begin_observe() -> void:
	phase = "observe"
	stare = 0.0
	stare_line = 0
	sounds.heart.volume_db = -10
	sounds.heart.play()
	var n := girls.size()
	hud.say(GameData.STOPS[stop].get("name", "Ga Nửa Đêm"), GameData.ARRIVAL[girls[0].id])
	hud.buttons.talk.text = "Hỏi chuyện"
	talk_id += 1
	for g in girls:
		if g.id == "shiro":
			g.bow_down()
	hud.buttons.none.text = "Không mở cửa"
	hud.show_choices(true)
	hud.buttons.wide.visible = false
	_pick(girls[0])
	skill = ""
	warned = false
	if "dao" in aboard and girls.any(func(g): return g.is_monster):
		if randf() < GameData.DAO_CHANCE:
			skill = GameData.DAO_SKILLS.pick_random()
		if OS.is_debug_build() and OS.has_feature("web"):
			skill = _debug_param("skill") if _debug_param("skill") else skill
	_warn(3.2)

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
	var t: Dictionary = GameData.DIALOGS[g.id][g.turn]
	talk_id += 1
	var mine := talk_id
	view.target = 1.0
	stare = 0.0
	hud.buttons.talk.visible = false
	hud.buttons.wide.visible = false
	g.raise_head()
	if g.id == "dao":
		g.stop_smiling()
	if g.id == "kuchi":
		g.smile(0.6)  # mắt thâm quầng suốt cuộc trò chuyện
	if t.has("ask"):
		hud.say("Bạn", "“%s”" % t.ask)
		await get_tree().create_timer(1.3).timeout
		if mine != talk_id:
			return
		if t.has("whistle"):
			sounds.whistle.play()
			g.hear_whistle()
			await get_tree().create_timer(1.3).timeout
			if mine != talk_id:
				return
	hud.say(GameData.NAMES[g.id], "“%s”" % t.line)
	hud.show_answers(t.choices)

func _answer(i: int) -> void:
	var g := picked
	var list: Array = GameData.DIALOGS[g.id]
	var c: Array = list[g.turn].choices[i]
	hud.answers.visible = false
	stare = 0.0
	hud.say(GameData.NAMES[g.id], "“%s”" % c[1])
	if c.size() > 2:
		if g.id == "bach":
			g.wink()
		else:
			g.smile()
	g.turn = (g.turn + 1) % list.size()
	hud.buttons.talk.text = "Hỏi lại từ đầu" if g.turn == 0 else "Hỏi tiếp"
	hud.buttons.talk.visible = true
	hud.buttons.wide.visible = true
	_warn(3.0)
	if g.turn == 0 and GameData.CLOSING.has(g.id):
		_closing(g)

## Sau lượt cuối, cô ấy xin lên tàu; bấm nút khác thì câu đang chờ bị hủy
func _closing(g: Girl) -> void:
	talk_id += 1
	var mine := talk_id
	await get_tree().create_timer(4.2).timeout
	for l in GameData.CLOSING[g.id]:
		if mine != talk_id:
			return
		hud.say(GameData.NAMES[g.id], "“%s”" % l)
		await get_tree().create_timer(2.0).timeout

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
		if g.is_monster:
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
	k.clues = g.clues
	sounds.train.volume_db = -30
	sounds.train.play()
	create_tween().tween_property(sounds.train, "volume_db", -8.0, 4.0)
	create_tween().tween_property(ride, "speed", 12.0, 6.0)
	hud.say("", "Cửa đóng lại. Tàu bắt đầu lăn bánh.")
	await hud.fade(0.0, 0.6)
	await _wait(0.8)
	await create_tween().tween_property(ride, "near", 1.0, 2.6).set_trans(Tween.TRANS_SINE).finished
	var who: String = GameData.NAMES[g.id]
	var lines: Array = GameData.KUCHI_ABOARD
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
	if skill == "seal":
		# Cô vừa lao tới thì lá bùa chặn lại giữa chừng
		hud.flash.color = Color(0.05, 0, 0.02, 0.3)
		await create_tween().tween_property(ride, "near", 1.5, 0.25).finished
		await _try_seal(k)
		hud.flash.color = Color(0, 0, 0, 1)
		await _wait(0.5)
	sounds.scream.play()
	# Cô lao tới: ánh đèn lóe lên đúng một nhịp
	hud.flash.color = Color(0.1, 0, 0.02, 0.25)
	await create_tween().tween_property(ride, "near", 3.0, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).finished
	await _scare(k)

## Lá bùa của Thanh Dao giữ quái vật bất động vài giây, rồi cháy hết
func _try_seal(g: Girl) -> void:
	if skill != "seal":
		return
	sounds.chime.play()
	hud.say("", "Lá bùa của Thanh Dao bay vút tới, ghim chặt tà linh tại chỗ!", true)
	await g.seal()
	hud.say("", "Lá bùa cháy rụi... tà linh cử động trở lại!")
	await _wait(1.3)
	hud.box.visible = false

func _wait(t: float) -> void:
	await get_tree().create_timer(t).timeout

func _board(g: Girl) -> void:
	g.state = "aboard"
	hud.say(GameData.REAL_NAMES[g.id], "“%s”" % GameData.BOARD_LINES[g.id])
	sounds.chime.play()
	g.set_focus(true)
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
			if g.is_monster:
				monsters += 1
				if g.id == "bach":
					g.turn_monster(1.2)
				else:
					g.reveal()
			else:
				humans += 1
				if GameData.LEFT_LINES.has(g.id):
					g.nod()
	left_behind += humans
	var msg := "Tàu rời ga."
	if monsters > 0 and humans > 0:
		msg = "Tàu rời ga. Có kẻ ngoài kia đã lộ nguyên hình... nhưng bạn cũng đã bỏ lại %d người thật." % humans
	elif monsters > 0:
		msg = "Tàu rời ga. Ngoài sân ga, một hình thù quỷ dị nhìn theo bạn. Bạn đã đúng."
	elif humans > 0:
		msg = GameData.LEFT_LINES.get(girls[0].id, "Tàu rời ga. Cô gái òa khóc nhìn theo. Bạn đã bỏ lại %d người thật." % humans)
	hud.say("", msg)
	await get_tree().create_timer(2.6).timeout
	_train_rolls()
	await hud.fade(1.0, 0.6)
	_next_stop()

func _train_rolls() -> void:
	sounds.train.volume_db = -40
	sounds.train.play()
	create_tween().tween_property(sounds.train, "volume_db", 0.0, 2.5)

func _next_stop() -> void:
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
	hud.show_card("Trời sáng rồi", "Bạn đã sống sót qua đêm nay.\nĐã cứu: %d người.   Bỏ lại: %d người." % [aboard.size(), left_behind], "Đi chuyến nữa", 0.5)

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
		await g.turn_monster(1.8)
		await _wait(0.9)
	else:
		for i in 3:
			hud.flash.color = Color(0, 0, 0, 0.85)
			await get_tree().create_timer(0.07).timeout
			hud.flash.color = Color(0, 0, 0, 0)
			if i == 0:
				g.reveal()
			await get_tree().create_timer(0.12).timeout
		await get_tree().create_timer(0.35).timeout
	await _try_seal(g)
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
	var help := "\nLá bùa của Thanh Dao chỉ giữ được nó trong vài giây." if skill == "seal" else ""
	hud.show_card("Cô ấy đã tóm được bạn" if g.id == "kuchi" else "Bạn đã bị cắn", "%s là linh thể giả dạng.\nDấu hiệu: %s.%s" % [GameData.REAL_NAMES[g.id], ", ".join(why), help], "Chơi lại ga này", 0.8)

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

## Chỉ có trong bản debug: ?stop=3&aboard=dao&skill=seal để kiểm thử nhanh
func _debug_param(n: String) -> String:
	return str(JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % n))

func _debug_start() -> void:
	if not (OS.is_debug_build() and OS.has_feature("web")):
		return
	stop = int(_debug_param("stop"))
	for id in _debug_param("aboard").split(",", false):
		aboard.append(id)
		ride.add_passenger(id)

## Chỉ có trong bản debug: cho phép kiểm thử tự động đọc trạng thái.
func _report() -> void:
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
	JavaScriptBridge.eval("window.tlt=" + JSON.stringify({"phase": phase, "buttons": rects, "close": view.close, "line": hud.line.text, "stop": stop, "aboard": aboard.size(), "skill": skill, "warned": warned, "left": left_behind, "girls": out, "picked": picked.id if picked else "", "fps": Engine.get_frames_per_second()}))
