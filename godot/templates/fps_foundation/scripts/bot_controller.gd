class_name FPSBotController
extends CharacterBody3D
## Lightweight bot brain. Add NavigationAgent3D as a child and keep authoritative damage on the server.

@export var target_path: NodePath
@export var move_speed := 3.5
@export var detection_range := 40.0
@export var attack_range := 25.0
@export var attack_damage := 10.0
@export var attack_cooldown := 0.5
var health := 100.0
var _cooldown := 0.0

func _physics_process(delta: float) -> void:
    _cooldown = maxf(_cooldown - delta, 0.0)
    var target := get_node_or_null(target_path) as Node3D
    if target == null: return
    var distance := global_position.distance_to(target.global_position)
    if distance > detection_range: return
    if distance > attack_range:
        velocity = global_position.direction_to(target.global_position) * move_speed
        move_and_slide()
    elif _cooldown <= 0.0 and target.has_method("apply_damage"):
        target.apply_damage(attack_damage); _cooldown = attack_cooldown

func apply_damage(amount: float) -> void:
    health = maxf(health - amount, 0.0)
    if health <= 0.0: queue_free()
