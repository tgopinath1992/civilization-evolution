extends BTShell
## Screen and controls of Civilization Evolution.

var game: CivGame
var view: CivStage
var _money: PanelContainer
var _coins: Label
var _rate: Label
var _where: PanelContainer
var _name: Label
var _step: Label
var _hint: Label
var _hand := 0.0
var _pin := ""

func _ready() -> void:
	tabs = ["finds", "grow", "map", "more"]
	tab_icons = {"finds": "finds/writing.webp", "grow": "people/food1.webp", "map": "finds/compass.webp", "more": "finds/paper.webp"}
	save_name = "civilization_evolution"
	save_version = CivGame.SAVE_VERSION
	stage_share = 0.65
	lively = true
	gift_icon = "finds/pot.webp"
	goal_defs = [{"stat": "grows", "step": 4, "growth": 1.25}, {"stat": "sparks", "step": 2, "growth": 1.15}, {"stat": "finds", "step": 1, "top": 24}, {"stat": "thoughts", "step": 5, "growth": 1.1}, {"stat": "golden", "step": 1}]
	colors.merge({"paper": Color("efdfc4"), "card": Color("fffaf0"), "ink": Color("33241a"), "soft": Color("6f5845"), "line": Color("dcc49c"), "accent": Color("a8591a"), "good": Color("2f7a4a"), "night": Color("2a1c20")}, true)
	for s in ["tap", "spark", "find", "buy", "good", "no", "age"]:
		BT.audio.register(s, "res://audio/%s.wav" % s)
	BT.audio.register("air", "res://audio/air.wav")
	start()
	BT.audio.music("air")

func _new_game() -> void:
	game = CivGame.new()
	game.achievement.connect(func(id: String) -> void:
		BT.audio.play("good")
		toast(BT.t("ach." + id)))
	game.found.connect(_on_found)
	game.golden_came.connect(func(_n: int) -> void:
		view.on_golden()
		BT.audio.play("age", 1.2)
		store())
	game.new_age.connect(_on_age)
	game.spark_came.connect(func() -> void: BT.audio.play("spark", 0.8, 0.3))
	game.spark_gone.connect(func(v: float) -> void:
		var p := view._spark_at
		view.say(p, "+" + BTNumber.short(v), Color("ffe27a"), 34)
		view.burst(p, Color("ffe27a"), 18)
		fly_coins(view.spark_place(), 7)
		BT.audio.play("spark", 1.1, 0.6))
	game.feast_began.connect(func() -> void:
		view.say(Vector3(0, 2.2, 2), BT.t("say.feast"), Color("ffd0ea"), 46)
		BT.audio.play("good", 1.2, 0.7))

func _on_found(id: String) -> void:
	view.on_found(id)
	BT.audio.play("find")
	BT.haptics.pulse(40)
	_pin = id
	store()
	var icon: Texture2D = load("res://assets/finds/%s.webp" % id)
	if auto:
		toast(BT.t("find." + id) + " · " + BT.t("when." + id), icon)
	else:
		later(popup.bind(icon, BT.t("find.small", {"p": BT.t("place." + id), "w": BT.t("when." + id)}), BT.t("find." + id), BT.t("fact." + id), [[BT.t("find.ok"), "good", null]], 210.0))
	if tab in ["finds", "map"]:
		open_tab.call_deferred(tab)

func _on_age(n: int) -> void:
	view.on_age()
	BT.audio.play("age")
	BT.haptics.pulse(70)
	view.say(Vector3(0, 2.2, 2), BT.t("age." + game.cfg.ages[n].id), Color("fff0a0"), 50)
	store()
	if tab != "more":
		open_tab.call_deferred(tab)

func _load_game(d: Dictionary) -> void:
	game.from_dict(d)

func _save_game() -> Dictionary:
	return game.to_dict()

func _make_stage() -> Control:
	view = CivStage.new()
	view.game = game
	view.font = heading
	view.group_pressed.connect(_send)
	view.idea_pressed.connect(_think)
	view.spark_pressed.connect(func() -> void:
		_hand = 2.0
		game.catch_spark())
	view.small_pressed.connect(_pick)
	view.age_pressed.connect(_ask_age)
	return view

func _send(k: int) -> void:
	_hand = 9.0
	view.hop(k)
	var p := view.group3(k) + Vector3(0, 1.9, 0)
	if game.send(k):
		view.say(p, BT.t("say.more", {"k": BT.t("one.%d" % k)}), CivStage.TINT[k].lightened(0.4), 26)
		view.burst(p - Vector3(0, 0.8, 0), CivStage.TINT[k], 10)
		BT.audio.play("tap", 0.9 + 0.12 * k, 0.6)
		BT.haptics.pulse(12)
	else:
		view.say(p, BT.t("say.none"), Color.WHITE, 26)
		BT.audio.play("no", 1.0, 0.4)

func _think() -> void:
	game.think()
	view.think()
	BT.audio.play("tap", randf_range(1.2, 1.45), 0.4)
	BT.haptics.pulse(8)

func _pick(id: String) -> void:
	if game.pick(id):
		BT.audio.play("tap")
		view._pop = 1.0
		if tab == "finds":
			open_tab.call_deferred(tab)
	elif game.known.has(id):
		_show(id)

func _show(id: String) -> void:
	popup(load("res://assets/finds/%s.webp" % id), BT.t("find.small", {"p": BT.t("place." + id), "w": BT.t("when." + id)}), BT.t("find." + id), BT.t("fact." + id), [[BT.t("find.ok"), "good", null]], 210.0)

func _ask_age() -> void:
	if game.can_advance() and _overlay == null:
		var a: String = BT.t("age." + game.cfg.ages[game.age + 1].id)
		popup(load("res://assets/finds/%s.webp" % game.finds_of(game.age + 1)[0].id), BT.t("age.small", {"a": BT.t("age." + game.cfg.ages[game.age].id)}), a, BT.t("age.text", {"a": a}), [[BT.t("age.go"), "good", func() -> void: game.advance()]], 190.0)

func _worth() -> float:
	return game.income()

func _auto() -> void:
	_hand -= 0.35
	if _hand <= 0.0:
		var k := game.help()
		if k >= 0:
			view.hop(k)
	var did := false
	for i in 3:
		did = auto_buy(game.ups, 0.9) or did
	if did:
		game.stats.add("grows")
		game.stats.raise_to("people", game.people())
		while game.share[0] + game.share[1] + game.share[2] < game.people():
			game.share[game.lacking()] += 1

func _big() -> Callable:
	if game.can_advance():
		return func() -> void: game.advance()
	return Callable()

func _make_hud() -> void:
	_money = dark_panel()
	hud.add_child(_money)
	var h := HBoxContainer.new()
	_money.add_child(h)
	h.add_child(BTUI.icon(load("res://addons/bt_engine/art/coin.webp"), 46))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	h.add_child(v)
	_coins = title("0", 36, Color("ffe08a"))
	v.add_child(_coins)
	_rate = BTUI.label("", 20, Color("f0dfd0"))
	v.add_child(_rate)
	_where = dark_panel()
	hud.add_child(_where)
	var w := VBoxContainer.new()
	w.add_theme_constant_override("separation", -6)
	_where.add_child(w)
	_name = title("", 27, Color.WHITE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_name)
	_step = BTUI.label("", 20, Color("f0dfd0"))
	_step.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_step)
	_hint = title("", 25, Color("fff2b8"))
	_hint.add_theme_color_override("font_outline_color", col("night"))
	_hint.add_theme_constant_override("outline_size", 12)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_hint)

func _layout_hud(inset: float) -> void:
	_money.position = Vector2(14, 14 + inset)
	_where.position = Vector2(hud.size.x - _where.size.x - 14, 14 + inset)
	_hint.position = Vector2(20, 104 + inset)
	_hint.size = Vector2(hud.size.x - 40, 40)
	air.purse = Vector2(46, 50 + inset)

func _tick(delta: float) -> void:
	game.tick(delta)

func _hint_now() -> String:
	if game.feast > 0.0:
		return BT.t("hint.feast")
	if game.can_advance():
		return BT.t("hint.age")
	if game.known.is_empty() and game.progress() < 0.25:
		return BT.t("hint.start")
	if game.known.size() == 1:
		return BT.t("hint.pick")
	if game.age < 2:
		return BT.t("hint.need", {"k": BT.t("one.%d" % game.lacking())})
	return ""

func _update() -> void:
	_coins.text = BTNumber.short(floorf(game.wallet.get_amount("coins")))
	_rate.text = "+%s" % BTNumber.short(game.income())
	_money.reset_size()
	_name.text = BT.t("age." + game.cfg.ages[game.age].id) if game.now != "" or game.golden == 0 else BT.t("age.golden", {"n": game.golden})
	_step.text = BT.t("hud.people", {"n": game.people()}) + "  ·  %d / %d" % [game.known.size(), game.cfg.finds.size()]
	_where.reset_size()
	_where.position.x = hud.size.x - _where.size.x - 14
	_hint.text = _hint_now()
	air.kind = ["sparks", "petals", "motes", "leaves", "motes", "stars"][game.age]
	air.color = [Color("ffb060"), Color("ffd0e0"), Color("fff0c0"), Color("9ccf7a"), Color("ffe6b0"), Color("dfe8ff")][game.age]
	air.rays = [0.05, 0.06, 0.05, 0.05, 0.03, 0.0][game.age]
	badge("finds", game.can_advance())
	badge("grow", game.ups.defs.keys().any(func(id: String) -> bool: return not game.ups.is_maxed(id) and game.wallet.get_amount("coins") >= game.ups.next_cost(id)))

func _fill_tab(id: String) -> void:
	match id:
		"finds": _tab_finds()
		"grow": _tab_grow()
		"map": _tab_map()
		"more": _tab_more()

func _tab_finds() -> void:
	if game.all_known():
		list.add_child(BTUI.label(BT.t("finds.golden", {"n": roundi(float(game.cfg.golden_bonus) * 100)}), 22, col("soft"), true))
	else:
		list.add_child(BTUI.label(BT.t("finds.info"), 22, col("soft"), true))
	for a in range(game.age, mini(game.age + 2, game.cfg.ages.size())):
		if a > game.age:
			list.add_child(title(BT.t("finds.later", {"a": BT.t("age." + game.cfg.ages[a].id)}), 24, col("soft")))
		for f in game.finds_of(a):
			var id: String = f.id
			var h := card()
			var i := BTUI.icon(load("res://assets/finds/%s.webp" % id), 88)
			h.add_child(i)
			var got := game.known.has(id)
			if a > game.age:
				i.modulate = Color(0.1, 0.1, 0.15, 0.5)
			words(h, BT.t("find." + id), BT.t("fact." + id) if got else BT.t("finds.mix", {"a": int(f.mix[0]), "b": int(f.mix[1]), "c": int(f.mix[2])}))
			if a == game.age and not got:
				var b := side_button(h, "", col("accent"), _pick.bind(id))
				live.append(func() -> void:
					b.disabled = game.now == id
					b.text = BT.t("finds.now") + " %d%%" % int(game.progress() * 100) if game.now == id else BT.t("finds.pick"))

func _tab_grow() -> void:
	var sum := BTUI.label("", 22, col("soft"), true)
	list.add_child(sum)
	live.append(func() -> void: sum.text = BT.t("grow.speed", {"n": "%.1f" % game.bonus() if game.bonus() < 100.0 else BTNumber.short(game.bonus())}))
	for id: String in game.ups.defs:
		var h := card()
		var i := BTUI.icon(null, 92)
		h.add_child(i)
		var w := words(h, "")
		var b := side_button(h, "", col("accent"), func() -> void: pass, load("res://addons/bt_engine/art/coin.webp"))
		b.pressed.connect(func() -> void:
			if game.grow(id):
				BT.audio.play("buy")
				bounce(b))
		var k: int = game.cfg.kinds.find(id)
		var look: int = game.cfg.ages[game.age].look
		i.texture = load("res://assets/people/%s%d.webp" % [id, look]) if k >= 0 else load("res://assets/finds/%s.webp" % ("wheat" if id == "family" else "painting"))
		live.append(func() -> void:
			var n := game.ups.level(id)
			var full := game.ups.is_maxed(id)
			w[0].text = "%s · %s" % [BT.t("grow." + id), BT.t("ui.level", {"n": n})]
			w[1].text = BT.t("grow.more", {"k": BT.t("kind.%d" % k), "n": roundi(n * float(game.cfg.upgrade_power) * 100)}) if k >= 0 else BT.t("grow.%s.info" % id, {"n": game.people() if id == "family" else n * 25})
			b.text = BT.t("ui.max") if full else BTNumber.short(game.ups.next_cost(id))
			b.disabled = full or game.wallet.get_amount("coins") < game.ups.next_cost(id))

func _tab_map() -> void:
	var map := Control.new()
	map.mouse_filter = MOUSE_FILTER_PASS
	map.size_flags_horizontal = SIZE_EXPAND_FILL
	map.clip_contents = true
	var t: Texture2D = load("res://assets/places/map.webp")
	map.resized.connect(func() -> void: map.custom_minimum_size.y = map.size.x * 0.5)
	map.custom_minimum_size.y = 300
	map.draw.connect(func() -> void:
		map.draw_texture_rect(t, Rect2(Vector2.ZERO, map.size), false)
		var now := Time.get_ticks_msec() * 0.001
		for f in game.cfg.finds:
			if game.known.has(f.id):
				var p := Vector2(float(f.at[0]), float(f.at[1])) * map.size
				var on: bool = f.id == _pin
				if on:
					var u := fmod(now, 1.4) / 1.4 if BT.motion() else 0.4
					map.draw_arc(p, 10.0 + 34.0 * u, 0, TAU, 32, Color(1, 1, 1, 1.0 - u), 4.0, true)
				map.draw_circle(p, 11.0 if on else 8.0, Color.WHITE)
				map.draw_circle(p, 7.5 if on else 5.5, Color("d8431f") if on else Color("a8591a"))
		if _pin != "":
			var f: Dictionary = game.cfg.finds[game.index_of(_pin)]
			var p := Vector2(float(f.at[0]), float(f.at[1])) * map.size
			var w := map.size.x * 0.13
			var q := Vector2(clampf(p.x, w * 0.6, map.size.x - w * 0.6), p.y - w * 0.72 if p.y > w * 1.3 else p.y + w * 0.72)
			map.draw_circle(q, w * 0.5, Color("fffaf0"))
			map.draw_texture_rect(load("res://assets/finds/%s.webp" % _pin), Rect2(q - Vector2(w, w) * 0.42, Vector2(w, w) * 0.84), false))
	list.add_child(map)
	live.append(map.queue_redraw)
	list.add_child(BTUI.label(BT.t("map.info") if game.known.size() else BT.t("map.none"), 22, col("soft"), true))
	for i in range(game.cfg.finds.size() - 1, -1, -1):
		var id: String = game.cfg.finds[i].id
		if game.known.has(id):
			var h := card()
			h.add_child(BTUI.icon(load("res://assets/finds/%s.webp" % id), 88))
			words(h, BT.t("find." + id), BT.t("place." + id) + "\n" + BT.t("when." + id))
			var b := side_button(h, BT.t("tab.map"), col("accent"), func() -> void:
				_pin = id
				BT.audio.play("tap")
				_scroll.scroll_vertical = 0)
			b.accessibility_name = BT.t("tab.map") + " " + BT.t("find." + id)

func _tab_more() -> void:
	list.add_child(title("%s  %d/%d" % [BT.t("more.achievements"), game.achievements.count(), game.cfg.achievements.size()], 26, col("ink")))
	var flow := HFlowContainer.new()
	flow.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(flow)
	for a in game.cfg.achievements:
		var got := game.achievements.done.has(a.id)
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", BTUI.box(col("good") if got else Color(col("line"), 0.6), 22, 12))
		p.add_child(BTUI.label(BT.t("ach." + a.id), 20, Color.WHITE if got else col("soft")))
		flow.add_child(p)
	fill_settings()

func _came_back(seconds: float) -> void:
	var v := game.apply_offline(seconds)
	if v > 0.0:
		later(popup.bind(load("res://assets/finds/wheat.webp"), "", BT.t("offline.title"), BT.t("offline.info", {"t": BTNumber.duration(seconds), "n": BTNumber.short(v)})))

func _key(code: Key) -> void:
	match code:
		KEY_Q: _send(0)
		KEY_W: _send(1)
		KEY_E: _send(2)
		KEY_SPACE:
			if game.spark > 0.0:
				game.catch_spark()
			elif game.can_advance():
				_ask_age()
			else:
				_think()
