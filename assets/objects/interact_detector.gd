extends GateTrigger

@export var interactions : Array[Interactable]

func _ready() -> void:
	for obj in interactions:
		if obj.oneshot:
			obj.interacted.connect(check_triggers)
		else:
			printerr("Ignored object %s for checking due to not being Oneshot" % obj.name)

func check_triggers() -> void:
	var isValid : bool = true
	for obj in interactions:
		if !obj.disabled:
			isValid = false
	if isValid:
		trigger()
