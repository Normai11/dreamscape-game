class_name modifierButton
extends Button
signal _modSelected

@onready var displayIcon : TextureRect = $Icon
@onready var displayHeader : RichTextLabel = $Texts/Header
@onready var displayDesc : RichTextLabel = $Texts/Description

@export var associatedModSelection : ModifierSelection

func set_details() -> void:
	var lang = DataStore.languageLines
	
	if associatedModSelection:
		displayIcon.texture = associatedModSelection.modifierIcon
		if lang:
			displayHeader.text = lang[associatedModSelection.titleLine][DataStore.curLanguage]
			displayDesc.text = lang[associatedModSelection.descriptionLine][DataStore.curLanguage]
		else:
			displayHeader.text = "No Language file!"
			displayDesc.text = "No Language file!"

func _ready() -> void:
	set_details()

func _on_pressed() -> void:
	_modSelected.emit(self)
	#GameManager.add_mod(associatedModSelection.dataName)
