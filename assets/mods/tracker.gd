extends ModifierEnemy

@onready var pin = $Pin
@onready var body : CharacterBody2D = $"."

@export var glideDistance : float = 3000
@export var glideSpeed : float = 2000.0
@export var glideTime : float = 0.9
@export var pauseTime : float = 0.4
@export var pinTime : float = 0.3

var realSpeed : float = 0.0
var pinPos : Vector2 = Vector2.ZERO
var originPos : Vector2 = Vector2.ZERO
var targetDir : Vector2 = Vector2.ZERO
var curState : int = 0
var curTimer : float = 0.0

func _physics_process(delta: float) -> void:
	curTimer += delta
	
	match curState:
		0:
			body.velocity = targetDir * realSpeed
			if curTimer >= pauseTime:
				originPos = body.global_position
				targetDir = originPos.direction_to(playerReference.global_position)
				pinPos = playerReference.global_position
				curTimer = 0.0
				curState = 1
		1:
			if curTimer >= pinTime:
				realSpeed = glideSpeed
				curTimer = 0.0
				curState = 2
		2:
			body.velocity = targetDir * realSpeed
			if curTimer >= glideTime:
				curTimer = 0.0
				curState = 0
	
	realSpeed = lerp(realSpeed, 0.0, 0.02)
	body.move_and_slide()
	pin.global_position = pinPos
