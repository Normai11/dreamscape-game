extends Node

const savePath : String = "user://saveData.gdsave"
const cfgPath : String = "user://settings.cfg"

@onready var loadingScreen : PackedScene = preload("res://menus/loading_screen.tscn")

@export var runData : Dictionary = {
	"exists" : false,
	"zone" : 0,
	"mods" : [],
	"upgrades" : []
}
@export var cfgData : Dictionary = {
	"lang" : "EN",
	"toggleSprint" : false
}

@export var curLanguage : int = 0
var languageLines : Array = []

func _ready() -> void:
	add_commands()
	languageLines = load_lang()
	load_save()

func add_commands() -> void:
	Console.add_command("save_data", save_data)
	Console.add_command("wipe_save", reset_save)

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

func save_data() -> void:
	var file = FileAccess.open(savePath, FileAccess.WRITE)
	if file == null:
		push_error("Can't get save data! %s" % FileAccess.get_open_error())
		return
	
	file.store_var(runData)

func save_cfg() -> void:
	pass

func load_save() -> void:
	var file = FileAccess.open(savePath, FileAccess.READ)
	if file == null:
		printerr("Save data does not exist! Creating new file.")
		save_data()
		return
	
	var getData = file.get_var()
	runData = getData

func load_cfg() -> void:
	pass

func reset_save() -> void:
	var file = DirAccess.remove_absolute(savePath)
	if file != OK:
		push_error("Failed to delete save! %s" % error_string(file))
		return
