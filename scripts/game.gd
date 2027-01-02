class_name CivGame
## All rules of Civilization Evolution. No drawing and no input here, so tests can play it.
## The people share three kinds of work, and every discovery needs its own mix of them.

signal achievement(id: String)
signal found(id: String)
signal golden_came(n: int)
signal new_age(n: int)
signal spark_came
signal spark_gone(coins: float)
signal feast_began

const SAVE_VERSION := 1
var cfg: Dictionary
var wallet := BTWallet.new()
var ups: BTLevels
var stats := BTStats.new()
var achievements: BTAchievements
var age := 0
var known := {}
## The discovery the people work on now, or "" in a golden age.
var now := ""
var done: Array = [0.0, 0.0, 0.0]
## How many people do food, knowledge and culture.
var share: Array = [2, 2, 2]
var golden := 0
var spark := 0.0
var feast := 0.0
var _spark_wait := 8.0
var _feast_wait := 55.0

func _init() -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://configurations/game.json"))
	ups = BTLevels.new(cfg.upgrades)
	achievements = BTAchievements.new(cfg.achievements)
	achievements.unlocked.connect(func(id: String) -> void: achievement.emit(id))
	now = cfg.finds[0].id

func people() -> int:
	return int(cfg.start_people) + ups.level("family")

func index_of(id: String) -> int:
	for i in cfg.finds.size():
		if cfg.finds[i].id == id:
			return i
	return -1

func finds_of(a: int) -> Array:
	return cfg.finds.slice(a * 4, a * 4 + 4)

func known_here() -> int:
	return finds_of(age).filter(func(f: Dictionary) -> bool: return known.has(f.id)).size()

func all_known() -> bool:
	return known.size() == cfg.finds.size()

func mix() -> Array:
	# A golden age asks for another mix each time.
	return cfg.finds[index_of(now)].mix if now != "" else [3 + golden * 5 % 4, 3 + golden * 3 % 5, 3 + golden * 7 % 3]

func size() -> float:
	# The order inside an age is free, so the price follows the number of things known.
	return float(cfg.cost) * pow(float(cfg.cost_growth), known.size()) * pow(float(cfg.golden_growth), golden)

func need(k: int) -> float:
	var m := mix()
	return size() * float(m[k]) / (float(m[0]) + float(m[1]) + float(m[2]))

func part(k: int) -> float:
	return clampf(done[k] / need(k), 0.0, 1.0)

func progress() -> float:
	return clampf((minf(done[0], need(0)) + minf(done[1], need(1)) + minf(done[2], need(2))) / size(), 0.0, 1.0)

func bonus() -> float:
	return pow(1.0 + float(cfg.find_bonus), known.size()) * pow(1.0 + float(cfg.age_bonus), age) * pow(1.0 + float(cfg.golden_bonus), golden)

func rate(k: int) -> float:
	return (1.0 + float(cfg.upgrade_power) * ups.level(cfg.kinds[k])) * bonus() * (2.0 if feast > 0.0 else 1.0)

func work() -> float:
	return share[0] * rate(0) + share[1] * rate(1) + share[2] * rate(2)

func income() -> float:
	return work() * float(cfg.ideas)

## The kind of work that is furthest behind, seen from the people who do it now.
func lacking() -> int:
	var w := 0
	var top := -1.0
	for k in 3:
		var left: float = maxf(need(k) - done[k], 0.0) / (rate(k) * (share[k] + 0.5))
		if left > top:
			top = left
			w = k
	return w

func _add(k: int, v: float) -> void:
	var fits := minf(v, maxf(need(k) - done[k], 0.0))
	done[k] += fits
	var rest := (v - fits) * float(cfg.spill)
	if rest > 0.0:
		var e := 0
		for j in 3:
			if part(j) < part(e):
				e = j
		done[e] = minf(done[e] + rest, need(e))

## Sends one more person to this work, from the group that is needed least.
func send(k: int) -> bool:
	var from := -1
	var low := INF
	for j in 3:
		if j != k and share[j] > 0:
			var left: float = maxf(need(j) - done[j], 0.0) / (rate(j) * share[j])
			if left < low:
				low = left
				from = j
	if from < 0:
		return false
	share[from] -= 1
	share[k] += 1
	return true

func pick(id: String) -> bool:
	var i := index_of(id)
	@warning_ignore("integer_division")
	if i < 0 or i / 4 != age or known.has(id) or id == now:
		return false
	# What was thought so far helps the other idea too.
	var had := progress()
	now = id
	for k in 3:
		done[k] = need(k) * had * 0.9
	return true

func think() -> float:
	var k := lacking()
	var v := work() * float(cfg.think)
	_add(k, v)
	stats.add("thoughts")
	_finish()
	return v

func catch_spark() -> float:
	if spark <= 0.0:
		return 0.0
	spark = 0.0
	var v := maxf(income() * 12.0, 6.0) * (1.0 + 0.25 * ups.level("wonder"))
	wallet.add("coins", v)
	_add(lacking(), size() * 0.04)
	stats.add("sparks")
	spark_gone.emit(v)
	achievements.check(stats)
	_finish()
	return v

func grow(id: String) -> bool:
	if not ups.buy(id, wallet):
		return false
	if id == "family":
		share[lacking()] += 1
	stats.raise_to("people", people())
	stats.add("grows")
	achievements.check(stats)
	return true

func can_advance() -> bool:
	return age + 1 < cfg.ages.size() and known_here() == 4

func advance() -> bool:
	if not can_advance():
		return false
	age += 1
	stats.raise_to("age", age)
	now = finds_of(age)[0].id
	done = [0.0, 0.0, 0.0]
	new_age.emit(age)
	achievements.check(stats)
	return true

func _finish() -> void:
	if can_advance() or part(0) < 1.0 or part(1) < 1.0 or part(2) < 1.0:
		return
	done = [0.0, 0.0, 0.0]
	if now == "":
		golden += 1
		stats.add("golden")
		golden_came.emit(golden)
	else:
		var id := now
		known[id] = true
		stats.add("finds")
		for f in finds_of(age):
			if not known.has(f.id):
				now = f.id
				break
		if all_known():
			now = ""
		found.emit(id)
	achievements.check(stats)

func tick(delta: float) -> void:
	wallet.add("coins", income() * delta)
	if not can_advance():
		for k in 3:
			_add(k, share[k] * rate(k) * delta)
		_finish()
	if spark > 0.0:
		spark -= delta
	else:
		_spark_wait -= delta
		if _spark_wait <= 0.0:
			_spark_wait = float(cfg.spark_every)
			spark = float(cfg.spark_time)
			spark_came.emit()
	if feast > 0.0:
		feast -= delta
	else:
		_feast_wait -= delta
		if _feast_wait <= 0.0:
			_feast_wait = float(cfg.feast_every)
			feast = float(cfg.feast_time)
			feast_began.emit()

## The best way to share the people for what is still missing.
func best_share() -> Array:
	var w := [0.0, 0.0, 0.0]
	var sum := 0.0
	for k in 3:
		w[k] = maxf(need(k) - done[k], 0.0) / rate(k)
		sum += w[k]
	if sum <= 0.0:
		return share.duplicate()
	var out := [0, 0, 0]
	var left := people()
	for k in 3:
		out[k] = int(floorf(w[k] / sum * people()))
		left -= out[k]
	while left > 0:
		var b := 0
		for k in 3:
			if w[k] / (out[k] + 0.5) > w[b] / (out[b] + 0.5):
				b = k
		out[b] += 1
		left -= 1
	return out

## One step of the autopilot: a few people change their work. Gives back where they went, or -1.
func help() -> int:
	if spark > 0.0 and spark < float(cfg.spark_time) - 3.5:
		catch_spark()
	var b := best_share()
	var to := 0
	var from := 0
	for k in 3:
		if b[k] - share[k] > b[to] - share[to]:
			to = k
		if b[k] - share[k] < b[from] - share[from]:
			from = k
	var gap: int = mini(b[to] - share[to], share[from] - b[from])
	if gap < maxi(1, int(people() * 0.06)):
		return -1
	@warning_ignore("integer_division")
	var n := clampi(1 + people() / 14, 1, gap)
	share[from] -= n
	share[to] += n
	return to

func apply_offline(seconds: float) -> float:
	var v := income() * seconds * 0.5
	wallet.add("coins", v)
	return v

func to_dict() -> Dictionary:
	return {"wallet": wallet.to_dict(), "ups": ups.to_dict(), "stats": stats.values, "done_ach": achievements.done, "age": age, "known": known, "now": now, "done": done, "share": share, "golden": golden}

func from_dict(d: Dictionary) -> void:
	wallet.from_dict(d.get("wallet", {}))
	ups.from_dict(d.get("ups", {}))
	for k in d.get("stats", {}):
		stats.values[k] = maxf(float(d.stats[k]), 0.0)
	achievements.from_dict(d.get("done_ach", {}))
	age = clampi(int(d.get("age", 0)), 0, cfg.ages.size() - 1)
	known = {}
	for i in cfg.finds.size():
		var id: String = cfg.finds[i].id
		# Everything from earlier ages is known for sure.
		if i < age * 4 or (i < age * 4 + 4 and d.get("known", {}).get(id, false)):
			known[id] = true
	golden = clampi(int(d.get("golden", 0)), 0, 2000) if all_known() else 0
	now = str(d.get("now", ""))
	var open := finds_of(age).filter(func(f: Dictionary) -> bool: return not known.has(f.id)).map(func(f: Dictionary) -> String: return f.id)
	if open.is_empty():
		now = "" if all_known() else finds_of(age)[3].id
	elif not (now in open):
		now = open[0]
	var a: Array = d.get("done", [])
	for k in 3:
		done[k] = clampf(float(a[k]), 0.0, need(k)) if k < a.size() and (a[k] is float or a[k] is int) else 0.0
	var s: Array = d.get("share", [])
	share = [0, 0, 0]
	for k in mini(s.size(), 3):
		share[k] = clampi(int(s[k]), 0, people() - share[0] - share[1] - share[2])
	share[0] += people() - share[0] - share[1] - share[2]
