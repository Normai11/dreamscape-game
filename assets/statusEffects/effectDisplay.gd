class_name StatusDisplay
extends TextureRect

@onready var ring : TextureProgressBar = $timeRing
@onready var underline : ColorRect = $underline

@export var manager : EffectManager
@export var linkEffects : Array[StatusEffect]
@export var linkUID : int = 0
@export var negativeColor : Color = Color.RED
@export var neutralColor : Color = Color.WHITE
@export var lowpriorityColor : Color = Color.GOLD

var displayStack : int = 0
var totalTime : float = 0.0
var timeTrack : StatusEffect

func _ready() -> void:
	if linkEffects[0].timed:
		ring.visible = true
		underline.visible = false
	else:
		underline.visible = true
		ring.visible = false
	
	if linkEffects[0].effectPotency < 0.0:
		modulate = negativeColor
	elif linkEffects[0].effectPotency == 0.0:
		modulate = lowpriorityColor
	else:
		modulate = neutralColor
	
	texture = manager.iconList[linkEffects[0].effectIcon]
	totalTime = linkEffects[0].effectTime
	update_static()

func _process(_delta: float) -> void:
	if !linkEffects.is_empty():
		ring.value = timeTrack.curTimer

func update_static() -> void:
	await get_tree().process_frame
	for effect in linkEffects:
		if !timeTrack:
			timeTrack = effect
		elif max(timeTrack.curTimer, effect.curTimer) == effect.curTimer:
			timeTrack = effect
	displayStack = linkEffects.size()
	
	ring.max_value = totalTime
	if displayStack > 1:
		$Label.text = str(displayStack)
	else:
		$Label.visible = false
