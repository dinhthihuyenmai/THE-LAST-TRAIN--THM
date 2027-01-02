extends RefCounted
## Ngọc Liên — Lưu Hồn Đăng, dành cho chiến đấu đường hầm có HP.
## Gọi protect_before_commit TRƯỚC khi ghi nhận tử vong; không hồi sinh người đã chết.
## Bộ xử lý trận chiến gọi reset_for_tunnel() khi bắt đầu đường hầm và kiểm tra
## is_protected() trước khi áp dụng sát thương, heal_if_due() mỗi nhịp cập nhật.

const TRIGGER_HP := 5
const HEAL_HP := 5
const PROTECT_SECONDS := 3.0
const DELAYED_SECONDS := 15.0
const PARTIAL_PROTECT_SECONDS := 1.0
const AMELIA_TREAT_USES := 2

var used := false
var target_id := ""
var protected_until := -1.0
var heal_at := -1.0

func reset_for_tunnel() -> void:
	used = false
	target_id = ""
	protected_until = -1.0
	heal_at = -1.0

# outcome: success / partial / sabotage. Không hiển thị danh tính thế thân qua UI.
func protect_before_commit(id: String, hp_before: int, hp_after_hit: int, max_hp: int,
		now: float, outcome: String = "success") -> Dictionary:
	var result := {"triggered": false, "hp": maxi(0, hp_after_hit)}
	if used or id.is_empty() or id == "lien" or hp_before <= 0 or max_hp <= 0 or hp_after_hit > TRIGGER_HP:
		return result
	used = true
	result.triggered = true
	if outcome == "sabotage":
		return result
	target_id = id
	result.hp = mini(max_hp, maxi(0, hp_after_hit) + HEAL_HP)
	protected_until = now + (PARTIAL_PROTECT_SECONDS if outcome == "partial" else PROTECT_SECONDS)
	if outcome != "partial":
		heal_at = now + DELAYED_SECONDS
	return result

func is_protected(id: String, now: float) -> bool:
	return id == target_id and not target_id.is_empty() and now < protected_until

func heal_if_due(id: String, hp: int, max_hp: int, now: float) -> int:
	if heal_at < 0.0 or id != target_id or now < heal_at:
		return hp
	heal_at = -1.0  # chỉ hồi một lần, kể cả khi người đó đã chết
	return mini(max_hp, hp + HEAL_HP) if hp > 0 else hp
