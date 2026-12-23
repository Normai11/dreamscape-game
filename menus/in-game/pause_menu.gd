extends Control

@onready var modDisplay : PackedScene = preload("res://menus/in-game/pause_mod_display.tscn")
@onready var settingsMenu : PackedScene = preload("res://menus/setting_menu.tscn")

@onready var categoryEnemy : GridContainer = $Mods/enemy
@onready var categoryUpgrade : GridContainer = $Mods/upgrade
@onready var hoverBox : Control = $hoverBox

@export var canQuit : bool = true

func _ready() -> void:
	add_selections()
	get_tree().paused = true

func kill_menu() -> void:
	get_tree().paused = false
	queue_free()

func add_selections() -> void:
	for selection in GameManager.modTrack:
		var display = modDisplay.instantiate()
		display.associatedMod = GameManager.modTrack[selection][3]
		display.stackCount = GameManager.modTrack[selection][0]
		display.sendData.connect(hoverBox.set_text)
		display.mouse_exited.connect(hoverBox.hide_box)
		categoryEnemy.add_child(display)
	for selection in GameManager.upgrdTrack:
		var display = modDisplay.instantiate()
		display.associatedMod = GameManager.upgrdTrack[selection][3]
		display.stackCount = GameManager.upgrdTrack[selection][0]
		display.sendData.connect(hoverBox.set_text)
		display.mouse_exited.connect(hoverBox.hide_box)
		categoryUpgrade.add_child(display)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause") && canQuit:
		kill_menu()

func _on_play_pressed() -> void:
	kill_menu()

func _on_settings_pressed() -> void:
	var menu = settingsMenu.instantiate()
	add_child(menu)

func reload() -> void:
	var loader = DataStore.loadingScreen.instantiate()
	loader.set_load("res://teststage.tscn")
	get_tree().change_scene_to_node(loader)
