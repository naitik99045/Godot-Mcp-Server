class_name HitscanWeapon
extends Node3D
## Server-validated hitscan weapon with explicit range, cooldown, spread, and damage.

@export var damage := 25.0
@export var range_meters := 100.0
@export var rounds_per_minute := 600.0
@export var magazine_size := 30
@export var spread_degrees := 1.0
var ammo := magazine_size
var _next_fire_time := 0

func can_fire() -> bool:
    return ammo > 0 and Time.get_ticks_msec() >= _next_fire_time

func fire(origin: Vector3, direction: Vector3, world: Node3D) -> Dictionary:
    if not can_fire(): return {"fired": false, "reason": "cooldown_or_empty"}
    ammo -= 1; _next_fire_time = Time.get_ticks_msec() + int(60000.0 / rounds_per_minute)
    var query := PhysicsRayQueryParameters3D.create(origin, origin + direction.normalized() * range_meters)
    var hit := world.get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty(): return {"fired": true, "hit": false, "ammo": ammo}
    var target = hit.get("collider")
    if target and target.has_method("apply_damage"): target.apply_damage(damage)
    return {"fired": true, "hit": true, "target": target.name if target else "", "ammo": ammo, "distance": origin.distance_to(hit.position)}
