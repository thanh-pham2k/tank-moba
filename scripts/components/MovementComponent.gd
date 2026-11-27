class_name MovementComponent
extends Node

## Moves a CharacterBody3D on the XZ plane and smoothly rotates the chassis visual.

@export var move_speed: float = 5.5
@export var turn_speed: float = 10.0

@export var acceleration := 55.0
@export var braking := 75.0

var _body: CharacterBody3D
var _chassis_visual: Node3D


func setup(body: CharacterBody3D, chassis_visual: Node3D, speed: float, chassis_turn_speed: float) -> void:
	_body = body
	_chassis_visual = chassis_visual
	move_speed = speed
	turn_speed = chassis_turn_speed


func move(input_dir: Vector2, delta: float) -> void:
	if _body == null:
		return

	var direction := input_dir.limit_length()
	var dir3 := Vector3(direction.x, 0.0, direction.y)
	var response := acceleration if direction.length_squared() > 0.001 else braking
	_body.velocity = _body.velocity.move_toward(dir3 * move_speed, response * delta)
	if dir3.length_squared() > 0.001:
		if _chassis_visual != null:
			var target_yaw := atan2(-dir3.x, -dir3.z)
			_chassis_visual.rotation.y = lerp_angle(_chassis_visual.rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

	_body.move_and_slide()
	_body.global_position.y = 0.0
