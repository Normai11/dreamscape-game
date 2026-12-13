extends StaticBody2D

@onready var playerCheck : Area2D = $playerCheck
@onready var playerCheckShape : CollisionShape2D = $playerCheck/shape
@onready var floorCheck : RayCast2D = $floorCheck
@onready var crush : StaticBody2D = $crushSolid
@onready var piston : StaticBody2D = $piston
@onready var pistonShape : CollisionShape2D = $piston/shape
@onready var warn : NinePatchRect = $playerCheck/Warning

@export var crushEasing : Curve
@export var crushTime : float = 0.67
@export var returnTime : float = 0.8

var playerReference : Player
var crushOrigin : float = 0.0
var crushDistance : float = 0.0
var crushTarget : float = 0.0
var crushState : int = 0
var curTimer : float = 0.0

func _ready() -> void:
	curTimer = 0.0
	crushState = 0
	crushOrigin = crush.global_position.y
	warn.modulate.a = 0.0

func _physics_process(delta: float) -> void:
	match crushState:
		0:
			pistonShape.disabled = true
			if playerCheck.has_overlapping_bodies():
				var getPlayer = playerCheck.get_overlapping_bodies()[0]
				if getPlayer is Player:
					playerReference = getPlayer
				if floorCheck.is_colliding():
					crushDistance = abs(floorCheck.get_collision_point().y - crushOrigin)
					crushTarget = floorCheck.get_collision_point().y
					playerCheck.position.y = crushDistance/2 + 40
					playerCheckShape.shape.size.y = crushDistance
					crushState = 1
		1:
			pistonShape.disabled = false
			curTimer += delta
			if crushEasing:
				var time = clamp(curTimer / crushTime, 0.0, 1.0)
				var curveValue = crushEasing.sample(time)
				crush.global_position.y = crushOrigin + (crushDistance * curveValue)
				if time >= 0.7:
					warn.modulate.a = 0.0
				else:
					warn.modulate.a = time * 1.5
			if curTimer >= crushTime:
				curTimer = returnTime
				crushState = 2
		2:
			curTimer -= delta
			var time = clamp(curTimer/returnTime, 0.0, 1.0)
			crush.global_position.y = crushOrigin + (crushDistance * time)
			if curTimer <= 0.0:
				crushState = 0
				curTimer = 0.0
	
	piston.position.y = (crush.position.y/2)# + 26
	pistonShape.shape.size.y = abs(26 - crush.position.y)
	warn.global_position.y = (crush.global_position.y - crushTarget) + crushTarget + 7
	warn.size.y = (crushTarget - crush.global_position.y)


func _on_damager_body_entered(body: Node2D) -> void:
	if body is Player: playerReference.damage_player()
