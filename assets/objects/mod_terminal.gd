extends Interactable

@onready var menu : PackedScene = preload("res://menus/in-game/terminal_menu.tscn")

func _interacted() -> void:
	super()
	GameManager.sceneCanvas.add_child.call_deferred(menu.instantiate())
