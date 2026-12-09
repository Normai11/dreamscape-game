class_name modifierButton
extends Button
signal _modSelected

@onready var displayIcon : TextureRect = $Icon
@onready var displayHeader : RichTextLabel = $Texts/Header
@onready var displayDesc : RichTextLabel = $Texts/Description

@export var displayProperty : StringName
@export var propertyParent : Node
@export var associatedModSelection : TerminalSelection
@export var isDisplay : bool = false

func set_details() -> void:
	var lang = DataStore.languageLines
	
	if associatedModSelection:
		displayIcon.texture = associatedModSelection.selectionIcon
		if lang:
			displayHeader.text = lang[associatedModSelection.titleLine][0]
			displayDesc.text = lang[associatedModSelection.descriptionLine][0]
		else:
			displayHeader.text = "No Language file!"
			displayDesc.text = "No Language file!"
	if propertyParent:
		var property = propertyParent.get(displayProperty)
		displayDesc.text = displayDesc.text % property

func _ready() -> void:
	set_details()
	self.disabled = isDisplay

func _on_pressed() -> void:
	_modSelected.emit(self)
	#GameManager.add_mod(associatedModSelection.dataName)
