extends Control

@onready var hoverBox : Control = $hoverBox

@export var buttonArray : Array[BaseButton]

func _ready() -> void:
	var lang = DataStore.languageLines
	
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

func _on_return_pressed() -> void:
	queue_free()
