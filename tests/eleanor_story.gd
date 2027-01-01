extends SceneTree
# godot --headless --script res://tests/eleanor_story.gd

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	Engine.time_scale = 35
	for choice in [-1, 0, 1, 2, 2, 2]:
		var game = load("res://scenes/main.tscn").instantiate()
		root.add_child(game)
		await process_frame
		game.hud.hide_card()
		game.stop = 12
		if choice != 1 and not (choice == 2 and get_meta("full", false)):
			for id in ["yuki", "dao", "hong", "tuyet", "victoria", "amelia"]:
				game.aboard.append(id)
				game.ride.add_passenger(id)
			if choice == 2:
				set_meta("full", true)
		elif choice == 2 and not get_meta("partial", false):
			set_meta("partial", true)
			for id in ["hong", "amelia"]:
				game.aboard.append(id)
				game.ride.add_passenger(id)
		var count = game.aboard.size()
		game._set_charm(true)
		game._arrive()
		assert(game.picked.id == "eleanor" and game.view._pics.sunset.visible)
		if choice == 0:
			for i in 3:
				for t in 3:
					game._on_action("talk")
					await create_timer(0.6).timeout
					assert(not game.picked.smiling)
					game._on_action("answer%d" % i)
					await create_timer(0.6).timeout
					assert(game.picked.smiling == (i == 1 and t > 0))
		if choice == -1:
			await game._leave()
		else:
			game._open([game.picked])
			while game.ride.guest == null:
				await process_frame
			assert(game.ride.near == 1.0)
			game.ride._process(0.0)
			for person in game.ride.people:
				assert(game.ride.guest.height * game.ride.guest.scale.y > person.height * person.scale.y)
				if person.id in ["dao", "amelia"]:
					assert(person.position.y > 536 and person.height * person.scale.y > 332)
					assert(absf(person.position.x - game.ride.guest.position.x) > 250)
			var gone := 0
			while game.phase != "quiz":
				if game.ticket_scene and not game.ticket_faces.is_empty():
					assert(game.ticket_faces.size() == count)
					for id in game.aboard:
						assert(game.ticket_faces.has(id))
					for person in game.ride.people:
						if not person.visible:
							gone = maxi(gone, game.ride.people.find(person) + 1)
				await process_frame
			assert(gone == count and game.ticket_scene == null and game.ride.guest.visible)
			assert(game.hud.answers.visible and game.ride.guest._mood == "punch")
			for person in game.ride.people:
				assert(not person.visible)
			game._on_action("answer%d" % choice)
		while game.phase not in ["end", "over"]:
			await process_frame
		if choice in [0, 1]:
			assert(game.phase == "over" and game.ride.guest._mood == "bow")
			game._on_action("card")
			assert(game.phase == "observe" and game.picked.id == "eleanor")
		else:
			assert(game.phase == "end")
		assert(game.charm and not game.amelia_used and game.aboard.size() == count)
		assert(game.ride.people.size() == count and game.ride.guest == null)
		for person in game.ride.people:
			assert(person.visible)
		print("PASS choice=", choice, " passengers=", count)
		Engine.time_scale = 1
		await create_timer(0.3).timeout
		for player in game.sounds.values():
			player.stop()
			player.stream = null
		await create_timer(0.25).timeout
		Engine.time_scale = 35
		game.queue_free()
		await process_frame
	quit()
