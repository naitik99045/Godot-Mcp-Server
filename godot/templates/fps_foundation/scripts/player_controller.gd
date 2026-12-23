class_name FPSPlayerController
extends CharacterBody3D
## Basic deterministic FPS controller: gravity, acceleration, jump, and collision-safe movement.

@export var walk_speed := 6.0
@export var sprint_speed := 9.0
@export var acceleration := 30.0
@export var jump_velocity := 5.5
@export var gravity := 18.0
var health := 100.0

func _physics_process(delta: float) -> void:
    if not is_on_floor(): velocity.y -= gravity * delta
    if Input.is_action_just_pressed("jump") and is_on_floor(): velocity.y = jump_velocity
    var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var wish_dir := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    var target := wish_dir * speed
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
    move_and_slide()

func apply_damage(amount: float) -> void:
    health = maxf(health - amount, 0.0)
    if health <= 0.0: queue_free()
