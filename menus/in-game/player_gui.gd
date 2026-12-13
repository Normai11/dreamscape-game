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
	$Label2.text = "HP: %s / %s" % [playerReference.health, playerReference.maxHits]
	if GameManager.curTimer < -0.49:
		$Label.modulate = Color.RED
	else:
		$Label.modulate = Color.WHITE

func get_status_effects() -> void:
	if addedStatusVisuals:
		for texture in addedStatusVisuals:
			texture.queue_free()
	addedStatusVisuals.clear()
	
	var existingUIDs : Dictionary[int, StatusDisplay]
	for status in playerReference.effectManager.effectNodes:
		if !status.hidden:
			if existingUIDs.has(status.uid):
				existingUIDs[status.uid].update_static()
				existingUIDs[status.uid].linkEffects.append(status)
			else:
				var texture = statusVisual.instantiate()
				texture.linkEffects.append(status)
				texture.manager = playerReference.effectManager
				texture.linkUID = status.uid
				existingUIDs[status.uid] = texture
				addedStatusVisuals.append(texture)
				statusContainer.add_child(texture)
