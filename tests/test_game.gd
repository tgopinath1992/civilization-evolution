extends BTTest

func test_mix_and_spill() -> void:
	var g := CivGame.new()
	near(g.need(0) + g.need(1) + g.need(2), g.size(), 0.001, "the parts are the whole")
	g.share = [6, 0, 0]
	g._add(0, g.need(0) + 40.0)
	near(g.part(0), 1.0, 0.001, "full")
	near(g.done[1] + g.done[2], 10.0, 0.001, "a quarter of what is too much helps the others")
	ok(g.lacking() != 0, "food is enough")

func test_send() -> void:
	var g := CivGame.new()
	g.done[0] = g.need(0)
	ok(g.send(1), "one more")
	eq(g.share, [1, 3, 2])
	g.share = [0, 6, 0]
	ok(not g.send(1), "all are there")

func test_find_and_age() -> void:
	var g := CivGame.new()
	ok(not g.advance(), "too early")
	var b := g.bonus()
	for i in 4:
		g.done = [1e9, 1e9, 1e9]
		for k in 3:
			g.done[k] = g.need(k)
		g.tick(0.001)
		eq(g.known.size(), i + 1)
	ok(g.bonus() > b * 2.0, "faster")
	ok(g.can_advance(), "the age is complete")
	g.tick(5.0)
	near(g.progress(), 0.0, 0.01, "nobody works before the new age begins")
	ok(g.advance() and g.now == "wheat" and g.progress() == 0.0, "farming")

func test_pick() -> void:
	var g := CivGame.new()
	g.done = [g.need(0) * 0.5, g.need(1) * 0.5, g.need(2) * 0.5]
	ok(g.pick("flute"), "another idea")
	near(g.progress(), 0.45, 0.001, "most of the thinking stays")
	ok(not g.pick("wheat"), "not in this age")
	ok(not g.pick("flute"), "already")

func test_golden() -> void:
	var g := CivGame.new()
	g.from_dict({"age": 5, "known": {"transistor": true, "satellite": true, "web": true, "station": true}})
	ok(g.all_known() and g.now == "", "everything is known")
	for k in 3:
		g.done[k] = g.need(k)
	g.tick(0.001)
	eq(g.golden, 1)

func test_autopilot() -> void:
	var g := CivGame.new()
	for i in 3000:
		g.tick(0.35)
		g.help()
		if i % 300 == 0:
			eq(g.share[0] + g.share[1] + g.share[2], g.people())
		if g.can_advance():
			g.advance()
	ok(g.known.size() > 2, "gets on by itself")

func test_save() -> void:
	var g := CivGame.new()
	g.wallet.add("coins", 1e3)
	g.grow("family")
	g.grow("mind")
	g.pick("pot")
	g.tick(3.0)
	var h := CivGame.new()
	h.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	eq(h.share, g.share)
	eq(h.now, g.now)
	near(h.done[0], g.done[0], 0.01)
	h.from_dict({"age": 99, "now": "nope", "share": [500, -3, "x"], "done": ["a"], "golden": 5, "known": {"bad": true}})
	ok(h.age == 5 and h.known.size() == 20 and h.now == "transistor" and h.golden == 0 and h.share[0] + h.share[1] + h.share[2] == h.people(), "broken save is cleaned")

func test_texts() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/en.json"))
	var g := CivGame.new()
	eq(g.cfg.finds.size(), 24)
	for f in g.cfg.finds:
		for k in ["find.", "place.", "when.", "fact."]:
			ok(t.has(k + f.id), k + f.id)
		ok(ResourceLoader.exists("res://assets/finds/%s.webp" % f.id), f.id)
	for a in g.cfg.ages:
		ok(t.has("age." + a.id), a.id)
	for a in g.cfg.achievements:
		ok(t.has("ach." + a.id), a.id)

func test_spark_and_offline() -> void:
	var g := CivGame.new()
	near(g.catch_spark(), 0.0, 0.001)
	g.spark = 5.0
	ok(g.catch_spark() > 0.0 and g.progress() > 0.03, "a good idea")
	ok(g.apply_offline(3600) > 0.0, "worked")
