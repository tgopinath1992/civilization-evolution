extends Node
## Real gameplay pictures for the website and stores. Needs a window:
## BT_GALLERY=out_folder godot --path . res://tests/store_shots.tscn
const POPUPS := [4]
var main: BTShell

func _ready() -> void:
	var out := OS.get_environment("BT_GALLERY")
	seed(8)
	for s in [["desktop", Vector2i(1600, 1000)], ["phone", Vector2i(720, 1480)]]:
		DisplayServer.window_set_size(s[1])
		for i in 6:
			if main:
				main.queue_free()
				await get_tree().process_frame
			main = load("res://scenes/main.tscn").instantiate()
			add_child(main)
			await get_tree().process_frame
			await scene(i)
			if "achievements" in main.game:
				main._tick(0.001)
			if not (i in POPUPS):
				main._queue.clear()
				main.close_popup()
			for c in main.hud.get_children():
				if c.get_meta("toast", false):
					c.free()
			await get_tree().create_timer(0.5).timeout
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/screen-%s%s.png" % [out, s[0], "" if i == 0 else "-%d" % (i + 1)])
	get_tree().quit()

func scene(i: int) -> void:
	var g: CivGame = main.game
	main.auto = false
	g.age = [0, 1, 3, 5, 2, 0][i]
	g.known = {}
	for f in g.cfg.finds.slice(0, g.age * 4 + [1, 2, 3, 2, 4, 0][i]):
		g.known[f.id] = true
	g.now = g.cfg.finds[mini(g.known.size(), g.age * 4 + 3)].id
	if i < 5:
		g.ups.levels = {"family": [4, 9, 20, 34, 15][i], "food": i * 3 + 1, "mind": i * 3, "art": i * 3, "wonder": i}
		var n := g.people()
		@warning_ignore("integer_division")
		g.share = [n * 3 / 10, n * 4 / 10, n - n * 3 / 10 - n * 4 / 10]
		for k in 3:
			g.done[k] = g.need(k) * [[0.7, 0.35, 0.5], [0.4, 0.8, 0.6], [0.9, 0.5, 0.75], [0.3, 0.55, 0.8], [1, 1, 1]][i][k]
		g.stats.values.merge({"finds": g.known.size(), "age": g.age, "people": n, "sparks": 7, "thoughts": 30, "grows": 20}, true)
		g.wallet.add("coins", [38.0, 940.0, 52000.0, 3.1e6, 6100.0][i])
		main._pin = g.cfg.finds[g.known.size() - 1].id
	g.spark = 7.0 if i in [1, 2] else 0.0
	g._spark_wait = 99.0
	g.feast = 14.0 if i == 2 else 0.0
	main.view._clock = 9.0
	main.view.has_turned = i != 5
	main.view.yaw = [0.0, 0.5, -0.35, 0.3, 0.0, 0.0][i]
	main._update()
	main.open_tab(["finds", "finds", "map", "grow", "finds", "finds"][i])
	await get_tree().create_timer(1.6).timeout
	if i == 4:
		main._ask_age()
