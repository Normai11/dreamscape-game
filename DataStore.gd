extends Node

@export var runData : Dictionary = {
	"zone" : 0,
	"mods" : []
}

@export var curLanguage : int = 0
var languageLines : Array = []

func _ready() -> void:
	languageLines = load_lang()

func load_lang() -> Array:
	var array : Array = []
	var file := FileAccess.open("res://languages/English.txt", FileAccess.READ)
	
	if file == null:
		printerr("Language file does not exist!!!!!")
		return array
	
	while not file.eof_reached():
		var line = file.get_line()
		array.append(line.split("&&&"))
	
	file.close()
	
	return array
