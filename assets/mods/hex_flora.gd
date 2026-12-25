extends Control

@onready var texture : TextureRect = $texture
@onready var anims : AnimationPlayer = $AnimationPlayer

@export var playerReference : Player
@export var swingRadius : Vector2 = Vector2(20, 10)
@export var swingSpeed : float = 4.33
@export var bloomTime : float = 0.91
@export var lingerTime : float = 5.0
@export var moveRequirement : float = 0.715

var effect : StatusEffect
var curState : int = 0
var curTimer : float = 0.0
var moveTime : float = 0.0
var textureOrigin : Vector2

func _ready() -> void:
	modulate.a = 0.57
	textureOrigin = texture.position

func cleanup() -> void:
	if effect:
		effect.expire_effect()
	queue_free()

func _process(delta: float) -> void:
	curTimer += delta
	if playerReference.is_moving():
		moveTime += delta
	
	match curState:
		0:
			var swingOffset : Vector2 = Vector2(sin(curTimer * swingSpeed) * swingRadius.x, sin(curTimer * swingSpeed * 2) * swingRadius.y)
			texture.position = textureOrigin + swingOffset
			
			if curTimer >= bloomTime:
				curTimer = 0.0
				if moveTime >= moveRequirement:
					queue_free()
				else:
					var lingerEffect : StatusEffect = StatusEffect.new()
					lingerEffect.configure_effect(0, 0.0, lingerTime, 1)
					
					anims.play("rot")
					playerReference.effectManager.add_effect(lingerEffect)
					
					modulate.a = 1.0
					curState = 1
		1:
			texture.position = lerp(texture.position, textureOrigin, 0.3)
			if curTimer >= lingerTime:
				queue_free()
