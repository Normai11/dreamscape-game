class_name RemapButton
extends Control

@onready var actionLabel : Label = $Action
@onready var remapButton : Button = $Mapper

@export var action : StringName

func _ready() -> void:
	set_process_unhandled_input(false)
	update_keybind_display()

func trigger_map(toggled : bool) -> void:
	set_process_unhandled_input(toggled)
	if toggled:
		remapButton.text = "..."
	else:
		update_keybind_display()

func update_keybind_display() -> void:
	actionLabel.text = action
	remapButton.text = InputMap.action_get_events(action)[0].as_text()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed():
		InputMap.action_erase_events(action)
		InputMap.action_add_event(action, event)
		remapButton.button_pressed = false
