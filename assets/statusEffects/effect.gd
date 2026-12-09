class_name StatusEffect
extends Node
signal expired

enum PROPERTY {
	CUSTOM,
	WALKSPD,
	RUNSPD,
	#ACCELERATION,
	#DECELERATION,
	GRAVITY,
	MAXHEALTH
}

@export var uid : int = 0
@export var active : bool = false
@export var hidden : bool = false
## What icon to grab for the status indicator. Managed by effectManager found in Player scene.
@export var effectIcon : int = 0
## What player property does the effect alter?
@export var effectProperty : PROPERTY = PROPERTY.CUSTOM
## The value at which the base property is multiplied by
@export var effectPotency : float = 1.0
## If the effect goes away after a certain amount of time or is permanent.
@export var timed : bool = true
## Only functional when Timed is true
@export var effectTime : float = 10.0

var curTimer : float = 0.0

func configure_effect(property : int, potency : float, time : float = -1.0, icon : int = 0) -> void:
	if time < 0.0:
		timed = false
	else:
		effectTime = time
	
	effectIcon = icon
	effectPotency = potency
	effectProperty = property as PROPERTY

func initialize_effect() -> void:
	curTimer = effectTime
	
	if effectProperty == PROPERTY.MAXHEALTH:
		timed = false
		effectPotency = 1.0

func set_active(on : bool) -> void:
	active = on

func _physics_process(delta: float) -> void:
	if !active:
		return
	
	if timed:
		curTimer -= delta
		if curTimer <= 0:
			expire_effect()

func expire_effect() -> void:
	active = false
	expired.emit(self)
