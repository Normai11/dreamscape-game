extends Interactable

@onready var solid : CollisionShape2D = $solid/CollisionShape2D

func _interacted(object : Player) -> void:
	if disabled:
		return
	super(object)
	solid.set_deferred("disabled", true)
	GameManager.saferoom_trigger(true)
	for node in get_tree().current_scene.get_children():
		if node is RoomManager:
			node.end_punishment()

func _hatch_destroy() -> void:
	GameManager.saferoom_trigger(true)
	for node in get_tree().current_scene.get_children():
		if node is RoomManager:
			node.end_punishment()
