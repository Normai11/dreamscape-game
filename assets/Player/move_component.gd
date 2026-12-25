extends Node
signal jumped
signal abilityActivated
signal slammed

@export var player : Player

func get_input() -> float:
	return Input.get_axis("moveLeft", "moveRight")

func is_moving() -> bool:
	if player.movingStates.has(player.stateMachine.currentState):
		return true
	else:
		return false

func get_can_interact() -> bool:
	if player.interactionStates.has(player.stateMachine.currentState):
		return true
	else:
		return false

func get_jump() -> bool:
	if player.is_on_floor() or player.curCoyote >= 0:
		return true
	else:
		return false

func get_sprint() -> bool:
	if player.sprinting:
		return true
	else:
		return false

func get_can_ability() -> bool:
	if player.abilityUsed:
		return false
	else:
		return true
