extends TextureRect

@onready var ring : TextureProgressBar = $timeRing
@onready var underline : ColorRect = $underline

@export var linkEffect : StatusEffect
@export var negativeColor : Color = Color.RED
@export var neutralColor : Color = Color.WHITE
@export var lowpriorityColor : Color = Color.GOLD

func _ready() -> void:
	if linkEffect:
		ring.max_value = linkEffect.effectTime
		if linkEffect.timed:
			ring.visible = true
			underline.visible = false
		else:
			ring.visible = false
			underline.visible = true
		
		if linkEffect.effectPotency < 0.0:
			modulate = negativeColor
		elif linkEffect.effectPotency == 0.0:
			modulate = lowpriorityColor
		else:
			modulate = neutralColor

func _process(_delta: float) -> void:
	if linkEffect:
		ring.value = linkEffect.curTimer
