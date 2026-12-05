extends Control

@onready var statusVisual : PackedScene = preload("res://assets/statusEffects/effectDisplay.tscn")
@onready var statusContainer : HBoxContainer = $Statuses

@export var playerReference : Player
@export var addedStatusVisuals : Array[TextureRect] = []

func _ready() -> void:
	if playerReference:
		playerReference.effectManager.effectsChanged.connect(get_status_effects)

func _process(delta: float) -> void:
	$Label.text = str(roundi(abs(GameManager.curTimer)))
	if GameManager.curTimer < -0.49:
		$Label.modulate = Color.RED
	else:
		$Label.modulate = Color.WHITE

func get_status_effects() -> void:
	if addedStatusVisuals:
		for texture in addedStatusVisuals:
			texture.queue_free()
	addedStatusVisuals.clear()
	
	for status in playerReference.effectManager.effectNodes:
		if !status.hidden:
			var texture = statusVisual.instantiate()
			texture.linkEffect = status
			addedStatusVisuals.append(texture)
			statusContainer.add_child(texture)
