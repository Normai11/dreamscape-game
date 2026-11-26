extends Control

var modQueue : Array[String] = []

func _on_button_4_pressed() -> void:
	for mod in modQueue:
		GameManager.add_mod(mod)
	#GameManager.refresh_mods()
	queue_free()

func debugaddline(text : String) -> void:
	$Label.text = $Label.text + "\n%s" % text

func handle_modSelection_selected(object : modifierButton) -> void:
	modQueue.append(object.associatedModSelection.dataName)
	debugaddline(object.associatedModSelection.dataName)
