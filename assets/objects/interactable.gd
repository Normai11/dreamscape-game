class_name Interactable
extends Node2D
signal interacted

@export var interactPrompt : String = ""
@export var oneshot : bool = false

var disabled : bool = false

func _interacted(object : Player) -> void:
	print("Object with prompt %s has been interacted!" % [interactPrompt])
	if oneshot:
		disable_object()
	interacted.emit()

func disable_object() -> void:
	disabled = true

func get_prompt() -> String:
	return interactPrompt
