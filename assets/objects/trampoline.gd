@tool
extends Area2D

@onready var ref : ReferenceRect = $editorHint
@onready var resizeComponent : Component = $resizeObjectComponent

@export var setSize : Vector2 = Vector2(160, 22):
	set(size):
		setSize = size
		if ref:
			ref.size = size
			ref.position = -size/2

func _ready() -> void:
	if Engine.is_editor_hint():
		set("setSize", setSize)
		return
	ref.queue_free()
	
	resizeComponent.targetSize = setSize

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	
	if has_overlapping_bodies():
		var getCollider = get_overlapping_bodies()[0]
		if getCollider is Player:
			if get_can_bounce(getCollider):
				bounce(getCollider)

func bounce(player : Player, vert : float = -1125.0) -> void:
	player.abilityUsed = false
	player.velocity.y = vert
	player.velocity.x += 125 * player.direction
	player.stateMachine.change_state(player.stateMachine.currentState, "move")

func smash(player : Player) -> void:
	bounce(player, -1575)

func get_can_bounce(player : Player) -> bool:
	if (Input.is_action_just_pressed("jump") && player.get_jump()) or player.stateMachine.currentState.name.to_lower() == "dashjump":
		return true
	#elif player.stateMachine.currentState.name.to_lower() == "slam":
		#return true
	else:
		return false
