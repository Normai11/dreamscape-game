extends TextureRect
signal sendData

@onready var stack : Label = $stack

@export var associatedMod : TerminalSelection
@export var stackCount : int

func _ready() -> void:
	if associatedMod:
		texture = associatedMod.selectionIcon
		stack.text = str(stackCount)
		if stackCount < 2:
			stack.visible = false

func _on_mouse_entered() -> void:
	var data : Array[int] = [associatedMod.titleLine, associatedMod.descriptionLine]
	sendData.emit(data)
