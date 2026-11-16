extends StaticBody2D

@export var triggers : Array[GateTrigger]
@export var open : bool = false
@export var inverse : bool = false

func _ready() -> void:
	for obj in triggers:
		obj.gateParent = self
		obj.triggerActivated.connect(check_triggers)
	
	if !inverse:
		$collision.set_deferred("disabled", false)
	else:
		$collision.set_deferred("disabled", true)

func check_triggers() -> void:
	var canOpen : bool = true
	for obj in triggers:
		if !obj.activated:
			canOpen = false
	if canOpen:
		open = true
		if !inverse:
			$collision.set_deferred("disabled", true)
		else:
			$collision.set_deferred("disabled", false)
