class_name MatchmakingService
extends Node
## Local queue implementation with skill/region grouping. Replace the queue with a server-authoritative service.

signal matched(match: Dictionary)
var queue: Array[Dictionary] = []
var searching := false

func enqueue(user_id: String, region := "local", skill := 1000) -> void:
    if queue.any(func(item): return item.user_id == user_id): return
    queue.append({"user_id": user_id, "region": region, "skill": skill, "joined_at": Time.get_ticks_msec()})
    searching = true
    _try_match()

func cancel(user_id: String) -> void:
    queue = queue.filter(func(item): return item.user_id != user_id)
    searching = not queue.is_empty()

func _try_match() -> void:
    if queue.size() < 2: return
    var first: Dictionary = queue[0]
    var candidate := -1
    for i in range(1, queue.size()):
        var item: Dictionary = queue[i]
        if item.region == first.region and abs(int(item.skill) - int(first.skill)) <= 250:
            candidate = i; break
    if candidate < 0: return
    var second: Dictionary = queue[candidate]
    queue.remove_at(candidate); queue.remove_at(0); searching = not queue.is_empty()
    matched.emit({"match_id": "local-%d" % Time.get_ticks_msec(), "players": [first.user_id, second.user_id], "region": first.region})
