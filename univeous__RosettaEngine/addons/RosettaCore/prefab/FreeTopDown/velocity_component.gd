class_name VelocityComponent
extends Node
@export var max_speed : float = 0.0
@export var friction : float = 0.0
@export var acceleration : float = 0.0
var velocity : Vector2


func accelerate(delta: float, direction : Vector2) -> void:
	velocity = velocity.lerp(direction * max_speed, acceleration * delta)


func decelerate(delta : float) -> void:
	if is_zero_approx(velocity.length()):
		velocity = Vector2.ZERO
		return
	velocity = velocity.lerp(Vector2.ZERO, friction * delta)


func move(character : CharacterBody2D) -> void:
	character.velocity = velocity
	character.move_and_slide()
	velocity = character.velocity


func apply_impulse(direction : Vector2, force : float, limit_length : bool) -> void:
	if limit_length:
		velocity = direction * clamp(force,0,max_speed)
	else:
		velocity = direction * force
