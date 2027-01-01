class_name StoryDefense
extends RefCounted

# Các lần gieo độc lập, không tiêu kỹ năng khi chỉ xét xác suất.
static func resolve(target: String, aboard: Array, dao_skill: String, amelia_used: bool,
		charm: bool, tuyet_roll: float, amelia_roll: float) -> Array[String]:
	var actions: Array[String] = []
	var ghost := target in ["shiro", "kuchi", "hy"]
	var spirit := ghost or target in ["bach", "agnes_demon"]
	var calm := ghost and "tuyet" in aboard and tuyet_roll < (0.33 if target == "hy" else 0.15)
	var seal := spirit and "dao" in aboard and dao_skill == "seal"
	var purify := spirit and "amelia" in aboard and not amelia_used and amelia_roll < (0.33 if target == "agnes_demon" else 0.20)
	if calm:
		return ["calm"]
	if seal:
		actions.append("seal")
		if "hong" in aboard:
			actions.append("sword")
			return actions
	if purify:
		actions.append("purify")
	else:
		actions.append("charm" if charm else "death")
	return actions
