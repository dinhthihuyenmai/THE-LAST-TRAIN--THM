extends SceneTree

var failures := 0
var cases := 0

func expect(target: String, team: Array, dao: String, used: bool, charm: bool, music: float, light: float, expected: Array) -> void:
	var result := StoryDefense.resolve(target, team, dao, used, charm, music, light)
	cases += 1
	if result != expected:
		failures += 1
		push_error("%s: expected %s, got %s" % [target, expected, result])

func _init() -> void:
	var all_allies := ["dao", "hong", "tuyet", "amelia"]
	for ghost in ["shiro", "kuchi"]:
		expect(ghost, all_allies, "seal", false, true, 0.149, 0.0, ["calm"])
		expect(ghost, ["tuyet"], "", false, false, 0.15, 0, ["death"])
	for ghost in ["shiro", "kuchi", "hy", "bach"]:
		expect(ghost, ["amelia"], "", false, true, 0, 0.199, ["purify"])
		expect(ghost, ["amelia"], "", false, true, 0, 0.20, ["charm"])
	expect("hy", all_allies, "seal", false, true, 0.329, 0, ["calm"])
	expect("hy", all_allies, "seal", false, true, 0.33, 0, ["seal", "sword"])
	expect("bach", ["tuyet"], "", false, false, 0, 0, ["death"])
	expect("agnes_demon", all_allies, "seal", false, true, 0, 0, ["seal", "sword"])
	expect("agnes_demon", ["dao", "amelia"], "seal", false, true, 0, 0, ["seal", "purify"])
	expect("agnes_demon", ["amelia"], "", false, true, 0, 0.329, ["purify"])
	expect("agnes_demon", ["amelia"], "", false, false, 0, 0.33, ["death"])
	expect("agnes_demon", all_allies, "warn", true, true, 0, 0, ["charm"])
	expect("agnes_demon", ["dao"], "seal", false, true, 0, 0, ["seal", "charm"])
	expect("agnes_demon", ["dao"], "seal", false, false, 0, 0, ["seal", "death"])
	expect("agnes_demon", ["hong"], "", false, false, 0, 0, ["death"])
	for human in ["evelyn", "agnes"]:
		expect(human, all_allies, "seal", false, true, 0, 0, ["charm"])
		expect(human, all_allies, "seal", false, false, 0, 0, ["death"])
	print("Defense: %d/%d" % [cases - failures, cases])
	quit(1 if failures else 0)
