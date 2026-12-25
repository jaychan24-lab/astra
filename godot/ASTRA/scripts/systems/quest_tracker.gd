extends RefCounted
## Runs one talk-based quest from a JSON file. Progress lives in memory until the save system exists.

signal changed
signal notice_requested(title: String, detail: String)

var star_coins: int = 0
var _quest: Dictionary = {}
var _step_index: int = 0

func load_quest(path: String) -> void:
	var source := load(path) as JSON
	if source == null or not source.data is Dictionary:
		push_error("Quest data could not be read: %s" % path)
		return
	_quest = source.data
	_step_index = 0
	changed.emit()

func is_completed() -> bool:
	return not _quest.is_empty() and _step_index >= _quest["steps"].size()

func title() -> String:
	return str(_quest.get("title", ""))

func objective() -> String:
	return str(_current_step().get("objective", ""))

func target_npc() -> String:
	return str(_current_step().get("npc", ""))

## Quest lines for this NPC, or an empty array when the NPC should use its usual dialogue.
func lines_for(npc_id: String) -> Array:
	if is_completed():
		return _quest.get("completed_lines", {}).get(npc_id, [])
	var step := _current_step()
	if npc_id == str(step.get("npc", "")):
		return step["lines"]
	return step.get("other_lines", {}).get(npc_id, [])

## Call after the player has read an NPC's dialogue to the end.
func finish_talk(npc_id: String) -> void:
	var step := _current_step()
	if step.is_empty() or npc_id != str(step["npc"]):
		return
	_step_index += 1
	if is_completed():
		var coins := int(_quest.get("reward", {}).get("star_coins", 0))
		star_coins += coins
		notice_requested.emit("任務完成：%s" % title(), "獲得 %d 星幣" % coins)
	elif step.has("notice"):
		notice_requested.emit(str(step["notice"]), objective())
	changed.emit()

func _current_step() -> Dictionary:
	if _quest.is_empty() or is_completed():
		return {}
	return _quest["steps"][_step_index]
