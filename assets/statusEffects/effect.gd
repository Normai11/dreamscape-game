class_name StatusEffect
extends Node
signal expired

enum PROPERTY {
	CUSTOM,
	WALKSPD,
	RUNSPD,
	ACCELERATION,
	DECELERATION,
	JUMPHEIGHT,
	MAXHEALTH
}

@export var active : bool = false
## What player property does the effect alter?
@export var effectProperty : PROPERTY = PROPERTY.CUSTOM
## The value at which the base property is multiplied by
@export var effectPotency : float = 1.0
## If the effect goes away after a certain amount of time or is permanent.
@export var timed : bool = true
## Only functional when Timed is true
@export var effectTime : float = 10.0
var curTimer : float = 0.0

func configure_effect(property : int, potency : float, time : float = -1.0) -> void:
	if effectTime < 0.0:
		timed = false
	else:
		effectTime = time
	
	effectPotency = potency
	effectProperty = property as PROPERTY

func initialize_effect() -> void:
	curTimer = effectTime
	
	if effectProperty == PROPERTY.MAXHEALTH:
		timed = false
		effectPotency = 1.0

func _physics_process(delta: float) -> void:
	if !active:
		return
	
	if timed:
		curTimer -= delta
		if curTimer <= 0:
			expire_effect()

func expire_effect() -> void:
	active = false
	expired.emit()
