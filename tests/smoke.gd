extends Node
## Opens the real game without a screen and uses every tab and pop-up.
func _ready() -> void:
	var main: BTShell = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.game.wallet.add("coins", 3e4)
	for i in 4000:
		main._process(0.1)
		if i % 5 == 0:
			main.view._process(0.1)
			main.air._process(0.1)
		if i % 7 == 0:
			main.close_popup()
	main._queue.clear()
	main.close_popup()
	print("     ", main.game.stats.values, " goals ", main.goals.number)
	var ok: bool = main.game.known.size() > 4 and main.game.stats.value("grows") > 5 and main.goals.number > 1
	main.air._gift = {}
	main.air.bring_gift()
	ok = ok and main.air.touch(main.air.gift_place())
	main.set_speed(4)
	main.set_speed(1)
	# By hand: send one more, think along, catch an idea, choose, go into the next age.
	main.auto = false
	var g: CivGame = main.game
	g.from_dict({"age": 1})
	g.ups.levels = {}
	g.share = [2, 2, 2]
	g.spark = 0.0
	g._spark_wait = 99.0
	g.feast = 0.0
	main.view._process(0.1)
	tap(main, main.view.button_at(1).get_center())
	ok = ok and g.share[1] == 3
	tap(main, main.view.centre())
	ok = ok and g.stats.value("thoughts") > 0.0
	tap(main, main.view.small_at(2))
	ok = ok and g.now == "maize"
	# Dragging turns the island and changes nothing.
	var yaw: float = main.view.yaw
	var was := str(g.share) + g.now
	main.view.press(main.view.centre())
	main.view.move(main.view.centre() + Vector2(60, 0))
	main.view.move(main.view.centre() + Vector2(190, 0))
	main.view.release(main.view.centre() + Vector2(190, 0))
	ok = ok and absf(main.view.yaw - yaw) > 0.1 and str(g.share) + g.now == was
	g.spark = 5.0
	main.view._process(0.1)
	tap(main, main.view.spark_place())
	ok = ok and g.spark == 0.0
	for k in [KEY_Q, KEY_W, KEY_E, KEY_SPACE]:
		main._key(k)
	g.feast = 4.0
	for i in 4:
		for k in 3:
			g.done[k] = g.need(k)
		main._tick(0.01)
		main._update()
		main.view._process(0.3)
		await get_tree().process_frame
	ok = ok and g.can_advance() and main._queue.size() + int(main._overlay != null) > 0
	main._queue.clear()
	main.close_popup()
	tap(main, main.view.centre())
	ok = ok and main._overlay != null
	main.close_popup()
	ok = ok and g.advance() and g.age == 2
	main.view._process(0.1)
	main._show("rice")
	main.close_popup()
	main._queue.clear()
	for t in main.tabs:
		main.open_tab(t)
		main._update()
		await get_tree().process_frame
		ok = ok and main.list.get_child_count() > 0
	main._came_back(4000.0)
	main.ask_reset()
	await get_tree().process_frame
	main.close_popup()
	BT.settings.set_value("high_contrast", true)
	BT.settings.set_value("large_text", true)
	BT.settings.set_value("reduced_motion", true)
	await get_tree().process_frame
	await get_tree().process_frame
	main.view._process(0.1)
	main.open_tab("more")
	ok = ok and main.list.get_child_count() > 4
	print("SMOKE ", "ok" if ok else "FAILED")
	get_tree().quit(0 if ok else 1)

func tap(main: BTShell, at: Vector2) -> void:
	main.view.press(at)
	main.view.release(at)
