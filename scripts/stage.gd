class_name CivStage
extends BTStage3D
## The people in 3D: three groups at work on an island that looks different in every age, and
## above them the discovery that fills with colour while their work rises into it.

signal group_pressed(k: int)
signal idea_pressed
signal spark_pressed
signal small_pressed(id: String)
signal age_pressed

const TINT := [Color("ffb03a"), Color("5cb8ff"), Color("ff86c0")]
const SPOT := [Vector2(-0.5, 0.1), Vector2(0.55, 0.0), Vector2(0.02, -0.72), Vector2(-0.95, -0.85), Vector2(1.0, -0.9), Vector2(0.05, 0.85)]
const MID := Vector3(0, 4.35, 0)
const SMALL := [Vector2(-2.5, -0.75), Vector2(-1.95, 0.55), Vector2(1.95, 0.55), Vector2(2.5, -0.75)]
## Sky high, low and below; stars, clouds, night; sun and the light around; ground and sea.
const LOOK := {
	"fire": [Color("3c3478"), Color("ffa468"), Color("7a4a5a"), 0.4, 0.35, 0.5, Color("ffb478"), Color("c4a8d8"), Color("b98a52"), Color("54608e")],
	"farm": [Color("4a9ae0"), Color("dcf2ff"), Color("7fb8c8"), 0.0, 0.7, 0.0, Color("fff0d4"), Color("c2d6f0"), Color("84c050"), Color("4fa9d0")],
	"city": [Color("3f8fd8"), Color("ffe8c0"), Color("8fb8b8"), 0.0, 0.35, 0.0, Color("ffe6b8"), Color("d0d4e8"), Color("d9b878"), Color("3f9cc4")],
	"learn": [Color("2f74d0"), Color("e4eefc"), Color("7fa8c8"), 0.0, 0.6, 0.0, Color("ffe8cc"), Color("c8d0f0"), Color("a8bc68"), Color("2f88bc")],
	"steam": [Color("7892b0"), Color("f0dcc0"), Color("8a98a0"), 0.0, 1.0, 0.0, Color("fff0d8"), Color("c4ccdc"), Color("88a860"), Color("5a8ca4")],
	"space": [Color("0a0e30"), Color("4454a8"), Color("141a48"), 1.0, 0.0, 0.7, Color("c8d8ff"), Color("a0a8e8"), Color("5c8c84"), Color("26387c")]}
## Model, direction in degrees (0 is in front), distance, size. They look to the middle.
const PLACE := {
	"fire": [["cave", 180, 5.9, 1.5], ["tent", 128, 5.4, 1.1], ["tent", 226, 5.6, 1.15], ["acacia", 152, 7.3, 1.5], ["acacia", 262, 6.4, 1.3], ["acacia", 70, 6.6, 1.35], ["painting", 205, 4.3, 0.7], ["fire", 0, 5.4, 0.8], ["acacia", 330, 7.2, 1.2], ["tent", 40, 6.6, 0.95]],
	"farm": [["hut", 176, 6.1, 1.5], ["hut", 142, 6.0, 1.2], ["hut", 218, 5.8, 1.25], ["field", 104, 5.9, 1.15], ["paddy", 256, 6.0, 1.15], ["field", 70, 6.2, 1.1], ["paddy", 292, 6.3, 1.1], ["jars", 160, 4.4, 0.8], ["fence", 196, 4.6, 0.9], ["tree", 195, 7.4, 1.7], ["tree", 124, 7.5, 1.5], ["hut", 20, 6.6, 1.0], ["fence", 340, 5.6, 0.9]],
	"city": [["ziggurat", 180, 6.5, 1.25], ["mudhouse", 128, 5.6, 1.3], ["mudhouse", 232, 5.6, 1.3], ["mudhouse", 262, 6.2, 1.15], ["palm", 150, 5.0, 1.5], ["palm", 210, 5.1, 1.5], ["palm", 98, 6.4, 1.6], ["well", 84, 5.0, 0.9], ["jars", 276, 4.7, 0.9], ["mudhouse", 50, 6.6, 1.1], ["palm", 318, 6.2, 1.5], ["mudhouse", 340, 7.0, 1.1]],
	"learn": [["dome", 180, 6.1, 1.3], ["observatory", 140, 6.0, 1.35], ["arches", 226, 5.9, 1.15], ["palm", 160, 4.8, 1.3], ["palm", 203, 4.9, 1.3], ["well", 100, 4.9, 0.8], ["palm", 258, 6.6, 1.6], ["tree", 110, 6.6, 1.5], ["observatory", 300, 6.6, 1.0], ["arches", 40, 6.9, 0.9], ["palm", 350, 6.6, 1.3]],
	"steam": [["factory", 172, 5.9, 1.25], ["glasshouse", 222, 5.7, 1.3], ["townhouse", 126, 5.5, 1.35], ["townhouse", 112, 6.3, 1.25], ["townhouse", 250, 6.3, 1.3], ["lamp", 148, 4.3, 1.1], ["lamp", 202, 4.4, 1.1], ["tree", 196, 7.1, 1.5], ["lamp", 90, 4.6, 1.1], ["lamp", 270, 4.6, 1.1], ["townhouse", 40, 6.7, 1.1], ["townhouse", 320, 6.7, 1.1], ["tree", 75, 6.6, 1.3]],
	"space": [["spire", 196, 6.6, 1.3], ["biodome", 226, 5.6, 1.15], ["ecotower", 168, 6.7, 1.3], ["pad", 132, 6.0, 1.1], ["ecotower", 262, 6.6, 1.0], ["biodome", 92, 6.0, 0.9], ["ecotower", 112, 7.4, 1.1], ["tree", 180, 4.9, 1.0], ["biodome", 30, 6.7, 0.8], ["ecotower", 330, 7.0, 0.8]]}
const GREEN := {"fire": ["rock", "grass", "rock", "grass", "bush"], "farm": ["flower", "grass", "bush", "flower", "tree"], "city": ["grass", "rock", "palm", "jars", "grass"], "learn": ["flower", "bush", "grass", "palm", "flower"], "steam": ["bush", "flower", "tree", "pine", "grass"], "space": ["flower", "bush", "tree", "grass", "pine"]}
const TALL := {"cave": 2.2, "tent": 1.5, "acacia": 1.8, "hut": 1.5, "ziggurat": 2.9, "mudhouse": 1.3, "palm": 1.8, "dome": 2.7, "observatory": 1.9, "arches": 1.5, "factory": 2.5, "glasshouse": 1.1, "townhouse": 2.1, "spire": 4.1, "biodome": 1.0, "ecotower": 3.0, "pad": 2.1, "tree": 1.8, "pine": 1.8, "lamp": 1.6}
var game: CivGame
var _big: MultiMeshInstance3D
var _fill := ShaderMaterial.new()
var _dim := {}
var _props: Array = []
var _built := ""
var _rise: Array = []
var _shown: Array = [0.0, 0.0, 0.0]
var _hop: Array = [0.0, 0.0, 0.0]
var _pop := 0.0
var _flash := 0.0
var _age_t := 9.0
var _spawn := [0.0, 0.3, 0.6]
var _spark_at := MID
## A finished discovery flies to its place in the row.
var _fly := {}

func _ready() -> void:
	super()
	models("res://assets/models.bin")
	# The discovery has the same surface as all the others, and stays dark above the filling line.
	var s := Shader.new()
	var code: String = toy.shader.code
	code = code.replace("varying float inner;", "varying float inner;\nvarying float tall;\nuniform float level = 0.0;\nuniform float low = 0.0;\nuniform float high = 1.0;\nuniform float gold = 0.0;")
	code = code.replace("	surface = COLOR.a;", "	surface = COLOR.a;\n	tall = (VERTEX.y - low) / max(high - low, 0.01);")
	var end := code.rfind("}")
	code = code.substr(0, end) + "	float line = level * 1.08 - 0.04 + 0.015 * sin(UV.x * 9.0 + clock * 4.0 + VERTEX.x * 6.0);
	float on = smoothstep(line + 0.012, line - 0.012, tall);
	ALBEDO = mix(vec3(0.05, 0.06, 0.13) + ALBEDO * 0.07, ALBEDO, on);
	EMISSION = mix(vec3(0.05, 0.055, 0.1), EMISSION + COLOR.rgb * (0.16 + 0.12 * gold), on);
	EMISSION += vec3(1.0, 0.75, 0.25) * exp(-pow((tall - line) * 30.0, 2.0)) * step(0.005, level) * step(level, 0.995) * 1.1;
	EMISSION += vec3(1.0, 0.9, 0.6) * exp(-pow((tall - fract(clock * 0.3) * 3.0 + 1.0) * 7.0, 2.0)) * on * (0.14 + 0.2 * gold);\n}\n"
	s.code = code
	_fill.shader = s
	_big = _holder("fire")
	_big.material_override = _fill
	_big.multimesh.instance_count = 1
	for f in game.cfg.finds:
		var b: AABB = _models[f.id].get_aabb()
		_dim[f.id] = {"c": b.get_center(), "k": 1.0 / maxf(b.size.x, maxf(b.size.y, b.size.z * 0.8)), "low": b.position.y, "high": b.end.y}
	yaw = 0.0
	pitch = 0.36
	pitch_min = 0.1
	pitch_max = 1.0
	idle_turn = 0.0
	idle_swing = 0.3
	turn_hint_at = 0.865
	fit = Vector2(8.3, 9.9)
	target = Vector3(0, 2.1, 0)
	lift = 0.045

# ---- places ----
func _up() -> Vector3:
	return cam.basis.y

## A place beside the discovery that always looks to the player.
func beside(off: Vector2) -> Vector3:
	return MID + cam.basis.x * off.x + _up() * off.y

func radius() -> float:
	return scale_at(MID) * 1.12

func centre() -> Vector2:
	return spot(MID)

func small_at(i: int) -> Vector2:
	return spot(beside(SMALL[i]))

func group3(k: int) -> Vector3:
	return Vector3((k - 1) * 2.75, 0, 2.3 if k == 1 else 1.35)

func group_at(k: int) -> Vector2:
	return spot(group3(k) + Vector3(0, 0.6, 0))

func button_at(k: int) -> Rect2:
	var w := minf(size.x * 0.3, 250.0)
	var wide := minf(size.x, 900.0)
	return Rect2(Vector2(size.x * 0.5 + (k - 1) * wide * 0.325 - w * 0.5, size.y - 92.0), Vector2(w, 64.0))

func shown(k: int) -> int:
	var n: int = game.share[k]
	return 0 if n == 0 else clampi(roundi(float(n) / game.people() * 9.0), 1, 6)

func spark_place() -> Vector2:
	return spot(_spark_at)

func hop(k: int) -> void:
	_hop[k] = 1.0

func think() -> void:
	_pop = maxf(_pop, 0.6)
	burst(MID, Color("fff0a0"), 7, 2.6)

func on_found(id: String) -> void:
	_pop = 1.0
	_fly = {"id": id, "t": 0.0, "to": game.index_of(id) % 4}
	burst(MID, Color("ffe27a"), 40, 4.0)
	for k in 3:
		_hop[k] = 1.0
	say(MID, BT.t("say.found"), Color("fff0a0"), 42)

func on_age() -> void:
	_age_t = 0.0 if BT.motion() else 9.0
	_flash = 1.0
	for i in 6:
		burst(Vector3(randf_range(-4, 4), randf_range(1, 4), randf_range(-3, 3)), TINT[i % 3], 20, 4.0)

func on_golden() -> void:
	_flash = 1.0
	_pop = 1.0
	for i in 8:
		burst(Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-3, 3)), Color("ffd84a"), 24, 3.5, 3.0)

func _scene_name() -> String:
	return game.cfg.ages[game.age].scene

func _round(a: float, d: float) -> Vector3:
	return Vector3(sin(a) * d, 0, cos(a) * d)

func _land() -> void:
	clear_still()
	_props.clear()
	var now := _scene_name()
	var l: Array = LOOK[now]
	still_t("disc", Transform3D(Basis.from_scale(Vector3(12.6, 1.1, 12.6)), Vector3(0, -0.75, 0)), l[9])
	still_t("disc", Transform3D(Basis.from_scale(Vector3(12.9, 1.6, 12.9)), Vector3(0, -0.86, 0)), Color("c8b08a") if now != "space" else Color("6a7cae"))
	sky.set_shader_parameter("drop", 0.42)
	still_t("disc", Transform3D(Basis.from_scale(Vector3(9.9, 0.8, 9.9)), Vector3(0, -0.28, 0)), Color("f0dca6") if now != "space" else Color("8ea4c8"))
	still_t("disc", Transform3D(Basis.from_scale(Vector3(9.3, 0.8, 9.3)), Vector3(0, -0.06, 0)), l[8])
	still_t("disc", Transform3D(Basis.from_scale(Vector3(4.1, 0.5, 4.1)), Vector3(0, 0.0, 0)), l[8].lerp({"fire": Color("d8b078"), "farm": Color("d8c890"), "city": Color("e8d0a0"), "learn": Color("ecdcc0"), "steam": Color("a8a49c"), "space": Color("c8d4e4")}[now], 0.8))
	still("plinth", Vector3.ZERO, 0, 0.9)
	match now:
		"steam":
			for i in 110:
				var a := i * TAU / 110.0
				still("rail", _round(a, 8.35) + Vector3(0, -0.05, 0), a + PI * 0.5, 1.0)
		"city", "learn", "farm":
			for i in 60:
				var a := i * TAU / 60.0
				still_t("disc", Transform3D(Basis.from_scale(Vector3(0.55, 0.1, 0.55)), _round(a, 8.3) + Vector3(0, -0.035, 0)), l[8].lerp(Color("d8b480"), 0.6))
		"space":
			for i in 40:
				var a := i * TAU / 40.0
				still_t("disc", Transform3D(Basis.from_scale(Vector3(0.1, 0.05, 0.1)), _round(a, 4.05) + Vector3(0, 0.03, 0)), Color("6fe0ff"))
	keep()
	for p in PLACE[now]:
		var a := deg_to_rad(p[1])
		_props.append({"id": p[0], "p": _round(a, p[2]), "turn": a + PI, "s": float(p[3]), "tall": float(TALL.get(p[0], 0.5)) * p[3], "a": a})
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 11 + game.age
	var green: Array = GREEN[now]
	for i in 16:
		var a := i * 2.39996
		var p := _round(a, rnd.randf_range(4.5, 7.6))
		var free := true
		for o in _props:
			free = free and o.p.distance_to(p) > (1.5 if o.s > 0.99 else 0.8)
		if free:
			var id: String = green[i % green.size()]
			_props.append({"id": id, "p": p, "turn": a * 3.0, "s": rnd.randf_range(0.6, 1.0), "tall": float(TALL.get(id, 0.5)), "a": a})

func _scene(real: float) -> void:
	var calm := 1.0 if BT.motion() else 0.0
	var t := _clock * calm
	if _built != _scene_name():
		_built = _scene_name()
		_land()
	_pop = maxf(_pop - real * 1.6, 0.0)
	_flash = maxf(_flash - real * 1.1, 0.0)
	_age_t += real
	var l: Array = LOOK[_built]
	air(l[0], l[1], l[2], l[4], l[3])
	light(Vector3(-50, 30 + rad_to_deg(yaw) * 0.4, 0), l[6], 0.64 if l[5] < 0.1 else 0.58, l[7], 0.4)
	toy.set_shader_parameter("night", l[5])
	# Houses that would stand between the player and the people duck down.
	var to_cam := Vector2(cam.position.x, cam.position.z).normalized()
	for i in _props.size():
		var p: Dictionary = _props[i]
		var s: float = p.s * ease(clampf(_age_t * 1.1 - i * 0.025, 0.0, 1.0), 0.3)
		if _age_t < 3.0:
			s *= 1.0 + 0.18 * sin(clampf(_age_t * 1.1 - i * 0.025, 0.0, 1.0) * PI)
		if s <= 0.01:
			continue
		var d := Vector2(p.p.x, p.p.z).normalized().dot(to_cam)
		var low: float = 1.0
		if p.tall > 0.9:
			low = lerpf(1.0, 0.7 / p.tall, smoothstep(0.55, 0.85, d))
		put_t(p.id, Transform3D(Basis(Vector3.UP, p.turn) * Basis.from_scale(Vector3(s, s * low, s)), p.p), Color(i * 1.3, 0, 0, 0))
	_movers(t)
	_people(real, t)
	_work(real)
	_idea(t, calm)

func _movers(t: float) -> void:
	for i in 6:
		var a := t * 0.01 + i * 1.05
		var p := _round(a, 15.0 + i % 3 * 2.0) + Vector3(0, [5.6, -3.4, 7.0][i % 3], 0)
		if _built != "space" and not hides(p):
			put("cloud", p, a, 1.9, Color(0, 0, 0.1, 0), LOOK[_built][1].lerp(Color.WHITE, 0.7))
	match _built:
		"fire":
			for i in 2:
				var a := t * 0.045 + 2.6 + i * 0.5
				put("mammoth", _round(a, 8.1), a + PI * 0.5, 0.95 - 0.35 * i, Color(t * 2.6 + i, 0.7, 0, 0))
			_birds(t)
		"farm":
			for i in 2:
				var a := t * 0.06 + 2.7 + i * 0.28
				put("ox", _round(a, 8.3), a + PI * 0.5, 1.0, Color(t * 3.4 + i, 0.7, 0, 0))
			_birds(t)
		"city":
			for i in 3:
				var a := t * 0.07 + 2.5 + i * 2.1
				put("ox", _round(a + 0.15, 8.3), a + 0.15 + PI * 0.5, 0.9, Color(t * 3.6 + i, 0.7, 0, 0))
				put("cart", _round(a, 8.3), a + PI * 0.5, 1.0, Color(t * 2.2, 0, 0, 0))
			_birds(t)
		"learn":
			for i in 3:
				var a := t * 0.05 + 2.4 + i * 2.1
				put_t("ship", Transform3D(Basis(Vector3.UP, a + PI * 0.5) * Basis(Vector3.BACK, 0.05 * sin(t * 1.6 + i)) * Basis.from_scale(Vector3.ONE * 1.3), _round(a, 11.3) + Vector3(0, -0.85 + 0.05 * sin(t * 1.3 + i), 0)), Color(i, 0, 0, 0))
			_birds(t)
		"steam":
			var a := t * 0.13 + 2.4
			put("engine", _round(a, 8.35) + Vector3(0, 0.05, 0), a + PI * 0.5, 1.05, Color(t * 7.0, 0, 0, 0))
			for i in 3:
				var b := a - 0.165 - i * 0.145
				put("wagon", _round(b, 8.35) + Vector3(0, 0.05, 0), b + PI * 0.5, 1.05, Color(t * 7.0, 0, 0, 0), [Color.WHITE, Color("ffe6a0"), Color("b8d8ff")][i])
			for j in 7:
				var u := fmod(t * 0.55 + j / 7.0, 1.0)
				_puff(_round(a + 0.06 - u * 0.24, 8.35) + Vector3(0, 1.2 + u * 1.5, 0), u, 1.3)
				for x in [-0.75, 0.13]:
					var c := _round(deg_to_rad(172), 6.4) + Vector3(-x, 3.1 + u * 1.5, 0)
					_puff(c + Vector3(u * u * 0.9, 0, 0), u, 1.5)
		"space":
			for i in 4:
				var a := t * (0.22 if i % 2 else -0.17) + i * 1.57
				put("pod", _round(a, 7.9 - (i % 2) * 2.6) + Vector3(0, 2.0 + (i % 2) * 2.9 + 0.12 * sin(t * 2.0 + i), 0), a + PI * (0.5 if i % 2 else -0.5), 0.9)
			var u := fmod(t, 17.0)
			var h := maxf(u - 4.0, 0.0)
			var p := _round(deg_to_rad(132), 6.0) + Vector3(0, 0.15 + h * h * 0.35, 0)
			if p.y < 30.0:
				put("rocket", p, 0.5, 1.1 * clampf(u, 0.0, 1.0))
				if u > 3.4:
					put("jet", p + Vector3(0, 0.1, 0), 0, 0.9 + 0.3 * sin(t * 31.0))
					for j in 8:
						var v := fmod(t * 1.3 + j * 0.125, 1.0)
						_puff(_round(deg_to_rad(132), 6.0) + Vector3(sin(j * 2.4) * v * 1.5, 0.2 + minf(h * h * 0.2, 1.4) * v, cos(j * 2.4) * v * 1.5), v, 1.6)
			put("satellite", _round(t * 0.11 + 2.8, 12.0) + Vector3(0, 7.4, 0), t * 0.3, 0.9)
			put("station", _round(-t * 0.05 + 3.5, 14.0) + Vector3(0, 8.6, 0), t * 0.1, 1.7)

func _puff(p: Vector3, u: float, s: float) -> void:
	if BT.motion():
		put("puff", p, u * 3.0, s * (0.2 + 0.7 * u) * minf((1.0 - u) * 3.0, 1.0), Color(0, 0, 0.1, 0))

func _birds(t: float) -> void:
	for i in 5:
		var a := t * 0.14 + 2.2 + i * 0.09
		put("bird", _round(a, 9.5 + (i % 3) * 0.6) + Vector3(0, 6.2 + sin(t * 0.8 + i) * 0.3 + (i % 2) * 0.4, 0), a + PI * 0.5, 1.0, Color(t * 3.4 + i, 1, 0, 0))

func _people(real: float, t: float) -> void:
	var look: int = game.cfg.ages[game.age].look
	var feast := game.feast > 0.0
	for k in 3:
		_hop[k] = maxf(_hop[k] - real * 1.8, 0.0)
		for i in shown(k):
			var s: float = i * 1.7 + k * 2.3
			var p := group3(k) + Vector3(SPOT[i].x, 0, SPOT[i].y) * 1.08
			# Each one walks a little round, and works in between.
			var go := sin(t * 0.42 + s * 1.9)
			var step := maxf(absf(go) - 0.55, 0.0) * 2.2
			p += Vector3(sin(t * 0.5 + s), 0, cos(t * 0.37 + s * 1.3)) * 0.14
			var turn := (1 - k) * 0.35 + 0.5 * sin(t * 0.33 + s)
			var up := absf(sin(t * 2.8 + s)) * 0.035 + sin(_hop[k] * PI) * 0.55 * (0.7 + 0.3 * sin(s))
			if feast:
				turn = t * 3.0 * (1.0 if i % 2 else -1.0) + s
				up += absf(sin(t * 6.5 + s)) * 0.34
			put("%s%d" % [game.cfg.kinds[k], look], p + Vector3(0, up, 0), turn, 0.8, Color(t * (7.0 if feast else 4.2) + s, 1.0 if feast else 0.35 + step, 0, 0.06 * sin(t * 2.8 + s)))
	if feast and BT.motion():
		if randf() < real * 2.2:
			burst(Vector3(randf_range(-4, 4), randf_range(3, 5.5), randf_range(-3, 2)), Color.from_hsv(randf(), 0.6, 1.0), 20, 3.0, 3.0)
		for i in 40:
			var u := fmod(t * 0.16 + i * 0.618, 1.0)
			put_t("confetti", Transform3D(Basis(Vector3(1, i % 3, 0.4).normalized(), t * 4.0 + i), Vector3(sin(i * 2.4) * 4.6 + sin(t + i) * 0.3, 7.0 - 7.0 * u, cos(i * 3.7) * 4.0)), Color(0, 0, 0.2, 0), Color.from_hsv(fmod(i * 0.137, 1.0), 0.65, 1.0))

func _work(real: float) -> void:
	for k in 3:
		_shown[k] = lerpf(_shown[k], game.part(k), minf(real * 5.0, 1.0))
		_spawn[k] -= real
		if _spawn[k] <= 0.0 and BT.motion():
			_spawn[k] = 0.6 / maxf(shown(k), 0.4) * (0.5 if game.feast > 0.0 else 1.0)
			if game.share[k] > 0 and not game.can_advance():
				var i := randi() % maxi(shown(k), 1)
				_rise.append({"k": k, "p": group3(k) + Vector3(SPOT[i].x, 1.5, SPOT[i].y), "t": 0.0, "b": Vector3(randf_range(-1, 1), 0.6, randf_range(0.2, 1.4))})
	for r in _rise:
		r.t += real * 1.05
	_rise = _rise.filter(func(r: Dictionary) -> bool: return r.t < 1.0)
	for r in _rise:
		var u: float = ease(r.t, 1.5)
		var p: Vector3 = r.p.lerp(MID, u) + r.b * sin(u * PI)
		put("orb", p, 0, 0.23 * (1.0 - 0.5 * u), Color(0, 0, 0.5, 0), TINT[r.k])
		for j in 2:
			var v := maxf(u - 0.05 * (j + 1), 0.0)
			put("orb", r.p.lerp(MID, v) + r.b * sin(v * PI), 0, 0.13 * (1.0 - 0.4 * j) * (1.0 - 0.5 * u), Color(0, 0, 0.5, 0), TINT[r.k].lightened(0.3))

## Turned to the player, with a model in the middle of it.
func _show(id: String, at: Vector3, wide: float, swing: float, glow := 0.0, tint := Color.WHITE) -> void:
	put_t(id, _pose(id, at, wide, swing), Color(0, 0, glow, 0), tint)

func _pose(id: String, at: Vector3, wide: float, swing: float) -> Transform3D:
	var d: Dictionary = _dim[id]
	var b := Basis(Vector3.UP, atan2(cam.basis.z.x, cam.basis.z.z) + swing).scaled(Vector3.ONE * wide * d.k)
	return Transform3D(b, at - b * d.c)

func _plate(at: Vector3, r: float, tint: Color, glow: float) -> void:
	var c := cam.basis
	put_t("disc", Transform3D(Basis(c.x * r, c.z * 0.12, -c.y * r), at - c.z * 0.75), Color(0, 0, glow, 0), tint)

func _idea(t: float, calm: float) -> void:
	_big.visible = not game.can_advance()
	var id := game.now if game.now != "" else str(game.cfg.finds[(game.golden * 7 + 3) % 24].id)
	if _big.visible:
		_plate(MID, 1.16, Color("1c2140"), 0.25)
		var z := 1.0 + 0.2 * sin(_pop * PI) + 0.02 * sin(t * 2.2)
		_big.multimesh.mesh = _models[id]
		_big.multimesh.set_instance_transform(0, _pose(id, MID + Vector3(0, 0.03 * sin(t * 1.6), 0), 1.55 * z, 0.55 * sin(t * 0.8) + (_pop * _pop * TAU if calm > 0.0 else 0.0)))
		_big.multimesh.set_instance_color(0, Color.WHITE)
		_big.multimesh.set_instance_custom_data(0, Color(0, 0, 0, 0))
		_fill.set_shader_parameter("level", game.progress())
		_fill.set_shader_parameter("low", _dim[id].low)
		_fill.set_shader_parameter("high", _dim[id].high)
		_fill.set_shader_parameter("gold", 1.0 if game.now == "" else 0.0)
		_fill.set_shader_parameter("clock", t)
	if game.now != "":
		var list := game.finds_of(game.age)
		for i in 4:
			var f: String = list[i].id
			var got: bool = game.known.has(f) and _fly.get("id", "") != f
			var p := beside(SMALL[i])
			_plate(p, 0.46, Color("ffe6a8") if got else Color("262c4c"), 0.25)
			_show(f, p, 0.7, 0.5 * sin(t * 1.1 + i), 0.12 if got else 0.0, Color.WHITE if got else Color(0.22, 0.24, 0.36))
	if not _fly.is_empty():
		_fly.t += get_process_delta_time() / maxf(Engine.time_scale, 0.01) * 1.1
		var u := ease(minf(_fly.t, 1.0), -2.0)
		_show(_fly.id, MID.lerp(beside(SMALL[_fly.to]), u) + Vector3(0, sin(u * PI) * 0.9, 0) + cam.basis.z, lerpf(1.6, 0.7, u), u * TAU, 0.3)
		if _fly.t >= 1.0:
			burst(beside(SMALL[_fly.to]), Color.WHITE, 8)
			_fly = {}
	if game.spark > 0.0:
		var u: float = 1.0 - game.spark / float(game.cfg.spark_time)
		_spark_at = Vector3(0, 2.75 + 0.25 * sin(u * 17.0), 0) + cam.basis.x * 3.0 * sin(u * 5.0 + 0.8) + Vector3(cam.basis.z.x, 0, cam.basis.z.z) * 2.0
		put("bulb", _spark_at - Vector3(0, 0.35, 0), t, 1.0 + 0.05 * sin(t * 5.0))
	for id_ in ["disc", "orb", "cloud", "bulb"]:
		if _crowd.has(id_):
			_crowd[id_].node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# ---- over the picture ----
func _symbol(k: int, at: Vector2, s: float, c: Color) -> void:
	over.draw_circle(at, s, c)
	var w := Color(1, 1, 1, c.a)
	match k:
		0:
			over.draw_line(at + Vector2(0, s * 0.65), at - Vector2(0, s * 0.6), w, s * 0.16, true)
			for j in 3:
				for d in [-1.0, 1.0]:
					over.draw_circle(at + Vector2(d * s * 0.27, -s * 0.45 + j * s * 0.34), s * 0.17, w)
		1:
			over.draw_circle(at - Vector2(0, s * 0.14), s * 0.42, w)
			over.draw_rect(Rect2(at + Vector2(-s * 0.18, s * 0.3), Vector2(s * 0.36, s * 0.3)), w)
		2:
			over.draw_circle(at + Vector2(-s * 0.24, s * 0.34), s * 0.24, w)
			over.draw_line(at + Vector2(-s * 0.05, s * 0.34), at + Vector2(-s * 0.05, -s * 0.52), w, s * 0.14, true)
			over.draw_line(at + Vector2(-s * 0.05, -s * 0.48), at + Vector2(s * 0.42, -s * 0.24), w, s * 0.2, true)

func _over() -> void:
	var calm := 1.0 if BT.motion() else 0.0
	var c := centre()
	var r := radius()
	var lack := game.lacking()
	# The ring has one part for each kind of work, as long as its share of the mix.
	if not game.can_advance():
		var m := game.mix()
		var sum: float = float(m[0]) + float(m[1]) + float(m[2])
		var a := -PI * 0.5
		for k in 3:
			var long := TAU * float(m[k]) / sum
			var from := a + 0.05
			var to := a + long - 0.05
			over.draw_arc(c, r * 1.1, from, to, 32, Color(0.1, 0.1, 0.2, 0.8), r * 0.2, true)
			if _shown[k] > 0.01:
				over.draw_arc(c, r * 1.1, from, lerpf(from, to, _shown[k]), 32, TINT[k] if _shown[k] < 0.995 else Color("7fe08a"), r * 0.15, true)
			_symbol(k, c + Vector2.from_angle((from + to) * 0.5) * r * 1.1, r * (0.15 + (0.025 * sin(_clock * 6.0) * calm if k == lack else 0.0)), TINT[k].darkened(0.35))
			a += long
		word(Vector2(c.x, c.y + r * 1.52), (BT.t("find." + game.now) if game.now != "" else BT.t("age.golden", {"n": game.golden + 1})) + "  %d%%" % int(game.progress() * 100.0), 30)
	else:
		var z := 1.0 + 0.04 * sin(_clock * 5.0) * calm
		var w := minf(size.x * 0.56, 380.0)
		over.draw_style_box(BTUI.box(Color("b8641c"), 30, 0, 4, Color("ffe9b0")), Rect2(c - Vector2(w, 84) * 0.5 * z, Vector2(w, 84) * z))
		word(c + Vector2(0, 11), BT.t("age.go"), 29)
	if game.now != "":
		for i in 4:
			var id: String = game.finds_of(game.age)[i].id
			over.draw_arc(small_at(i), r * 0.44, 0, TAU, 40, Color("e0a93a") if game.known.has(id) else (Color.WHITE if id == game.now else Color(1, 1, 1, 0.45)), 5.0 if id == game.now else 3.0, true)
	for k in 3:
		var b := button_at(k)
		var hot := k == lack and not game.can_advance()
		over.draw_style_box(BTUI.box(Color(TINT[k].darkened(0.55), 0.95), 24, 0, 4 if hot else 2, Color("fff0a0") if hot else Color(1, 1, 1, 0.5)), b)
		_symbol(k, b.position + Vector2(36, 32), 21.0, TINT[k].darkened(0.15))
		over.draw_string(font, b.position + Vector2(66, 43), str(game.share[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color.WHITE)
		var p := b.position + Vector2(b.size.x - 34, 32)
		over.draw_circle(p, 20.0 + (2.0 * sin(_clock * 6.0) * calm if hot else 0.0), Color.WHITE)
		over.draw_rect(Rect2(p - Vector2(10, 2.5), Vector2(20, 5)), TINT[k].darkened(0.55))
		over.draw_rect(Rect2(p - Vector2(2.5, 10), Vector2(5, 20)), TINT[k].darkened(0.55))
	if game.spark > 0.0:
		var p := spark_place()
		for i in 8:
			var d := Vector2.from_angle(i * TAU / 8.0 + _clock * 0.8 * calm)
			over.draw_line(p + d * r * 0.5, p + d * r * 0.66, Color("fff3b0"), 4.0, true)
	if _flash > 0.0:
		over.draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.97, 0.85, _flash * _flash * 0.9))

func _tap(at: Vector2) -> void:
	for k in 3:
		if button_at(k).grow(6).has_point(at):
			group_pressed.emit(k)
			return
	if game.spark > 0.0 and at.distance_to(spark_place()) < maxf(radius() * 0.7, 60.0):
		spark_pressed.emit()
		return
	if at.distance_to(centre()) < radius() * 1.25:
		if game.can_advance():
			age_pressed.emit()
		else:
			idea_pressed.emit()
		return
	if game.now != "":
		for i in 4:
			if at.distance_to(small_at(i)) < radius() * 0.5:
				small_pressed.emit(str(game.finds_of(game.age)[i].id))
				return
	var near := -1
	for k in 3:
		if at.distance_to(group_at(k)) < scale_at(group3(k)) * 1.3 and (near < 0 or at.distance_to(group_at(k)) < at.distance_to(group_at(near))):
			near = k
	if near >= 0:
		group_pressed.emit(near)
