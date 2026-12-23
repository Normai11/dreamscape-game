extends State

var player : Player

func enter() -> void:
	player = machine.get_parent()
	player.canPause = false

func physics_update(delta) -> void:
	player.velocity.y += (player.gravity * player.effectManager.totalJumpMult) * delta
	player.velocity.x = lerp(player.velocity.x, 0.0, player.deceleration * (player.airMultiplier if !player.is_on_floor() else 1.0) * delta)
	
	player.move_and_slide()

func exit() -> void:
	player.canPause = true
