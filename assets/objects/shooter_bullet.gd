extends Area2D

@onready var crosshair : TextureRect = $warn

@export var playerReference : Player
@export var predictMult : Vector2 = Vector2(1.48, 3.5)
@export var introTimer : float = 0.75
@export var trackTimer : float = 3.0
@export var shootTimer : float = 0.77

var curState : int = 0
var curTimer : float = 0.0

func _physics_process(delta: float) -> void:
	curTimer += delta
	
	match curState:
		0:
			global_position = playerReference.global_position
			if curTimer >= introTimer:
				curTimer = 0.0
				curState = 1
		1:
			var target = playerReference.velocity / predictMult
			global_position = lerp(global_position, playerReference.global_position + target, 0.077)
			if curTimer >= trackTimer:
				curTimer = 0.0
				curState = 2
		2:
			crosshair.scale = lerp(crosshair.scale, Vector2(1.5, 1.5), 0.3)
			if curTimer >= shootTimer:
				if self.has_overlapping_bodies():
					var getBodies = self.get_overlapping_bodies()
					if getBodies[0] is Player:
						print("ouchhhh nice pic tho")
				queue_free()
