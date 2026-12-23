class_name GameRules
extends Node
## Server-authoritative match rules. Keep scoring and win conditions on the authority in multiplayer.

signal score_changed(team: int, score: int)
signal round_finished(winner: int)
@export var score_limit := 50
@export var round_time_seconds := 600.0
var scores := {0: 0, 1: 0}
var elapsed := 0.0
var finished := false

func _process(delta: float) -> void:
    if finished: return
    elapsed += delta
    if elapsed >= round_time_seconds: finish_round(0 if scores[0] >= scores[1] else 1)

func register_kill(killer_team: int) -> void:
    if finished or not scores.has(killer_team): return
    scores[killer_team] += 1; score_changed.emit(killer_team, scores[killer_team])
    if scores[killer_team] >= score_limit: finish_round(killer_team)

func finish_round(winner: int) -> void:
    if finished: return
    finished = true; round_finished.emit(winner)
