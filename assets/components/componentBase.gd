class_name Component
extends Node
signal oneshotComplete

@export var oneshot : bool = true

func _ready() -> void:
	if !Engine.is_editor_hint():
		if oneshot:
			oneshotComplete.connect(kill)
			oneshot_action()

func oneshot_action() -> void:
	pass

func kill() -> void:
	queue_free()
