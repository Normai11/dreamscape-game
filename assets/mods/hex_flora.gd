extends Control

@onready var texture : TextureRect = $texture
@onready var anims : AnimationPlayer = $AnimationPlayer

@export var playerReference : Player
@export var bloomTime : float = 0.81
@export var lingerTime : float = 5.0

var curState : int = 0
var curTimer : float = 0.0

func _ready() -> void:
	modulate.a = 0.57

func _process(delta: float) -> void:
	curTimer += delta
	
	match curState:
		0:
			if curTimer >= bloomTime:
				curTimer = 0.0
				if playerReference.is_moving():
					queue_free()
				else:
					var lingerEffect : StatusEffect = StatusEffect.new()
					lingerEffect.configure_effect(0, 0.0, lingerTime, 0)
					
					anims.play("rot")
					playerReference.effectManager.add_effect(lingerEffect)
					
					modulate.a = 1.0
					curState = 1
		1:
			if curTimer >= lingerTime:
				queue_free()
