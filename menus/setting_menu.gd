extends Control

@onready var remapButton : PackedScene = preload("res://menus/settings_remap_button.tscn")
@onready var hoverBox : Control = $hoverBox
@onready var keybindContainer : VBoxContainer = $Tabber/Keybinds/Scroller/Margins/KeyList
@onready var lang = DataStore.languageLines

@export var buttonArray : Array[BaseButton]
@export var keybindList : Array[StringName]

func _ready() -> void:
	setup_setting_buttons()
	setup_keybinds()

func setup_keybinds() -> void:
	for action in keybindList:
		var remapper : RemapButton = remapButton.instantiate()
		remapper.action = action
		keybindContainer.add_child(remapper)

func setup_setting_buttons() -> void:
	for setting in buttonArray:
		var findProperty = setting.find_child("settingPropertyComponent")
		var findText = setting.find_child("hoverTextComponent")
		var getName = setting.get_child(0)
		if findProperty:
			setting.button_pressed = DataStore.cfgData.get(findProperty.pathName, false)
		if findText:
			setting.mouse_entered.connect(findText.emit_data)
			setting.mouse_exited.connect(hoverBox.hide_box)
			findText.send_data.connect(hoverBox.set_text)
		if getName is RichTextLabel:
			getName.text = lang[findText.headerLine][0]
		
		if setting is CheckButton:
			setting.pressed.connect(toggle_button.bind(setting))

func toggle_button(button : BaseButton) -> void:
	if button is CheckButton:
		var findProperty = button.find_child("settingPropertyComponent")
		if findProperty:
			DataStore.cfgData.set(findProperty.pathName, button.button_pressed)

func toggle_sprint(toggled_on: bool) -> void:
	DataStore.cfgData["toggleSprint"] = toggled_on

func save_keybinds() -> void:
	for bind in keybindContainer.get_children():
		DataStore.cfgData["keybinds"][bind.action] = InputMap.action_get_events(bind.action)[0].as_text()

func _on_return_pressed() -> void:
	save_keybinds()
	queue_free()
