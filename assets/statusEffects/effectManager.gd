class_name EffectManager
extends Node
signal effectsChanged

@export var iconList : Array[AtlasTexture]
@export var effectNodes : Array[StatusEffect]
@export var totalWalkspdMult : float = 1.0
@export var totalRunspdMult : float = 1.0
#@export var totalAccelMult : float = 1.0
#@export var totalDecelMult : float = 1.0
## Effects gravity, not jump height.
@export var totalJumpMult : float = 1.0
@export var totalMaxHealth : int = 1

func add_commands() -> void:
	Console.add_command("add_test_effect", test_add_effect)

func test_add_effect() -> void:
	var testEffect = StatusEffect.new()
	testEffect.configure_effect(2, -0.0, 4.0)
	add_effect(testEffect)

func _ready() -> void:
	add_commands()

func refresh_multipliers() -> void:
	totalJumpMult = 1.0
	totalRunspdMult = 1.0
	totalWalkspdMult = 1.0
	totalMaxHealth = 1
	
	for effect in effectNodes:
		match effect.effectProperty:
			1: #walk
				totalWalkspdMult += effect.effectPotency
			2: #run
				totalRunspdMult += effect.effectPotency
			3: #grav
				totalJumpMult += effect.effectPotency
			4: #maxhp
				totalMaxHealth += roundi(effect.effectPotency)
	
	effectsChanged.emit()

func add_effect(effect : StatusEffect) -> void:
	effect.expired.connect(clear_expired_effect)
	add_child(effect)
	effect.initialize_effect()
	effect.set_active(true)
	
	effectNodes.append(effect)
	refresh_multipliers()

func clear_expired_effect(effect : StatusEffect) -> void:
	var getNode = effectNodes.find(effect)
	
	if getNode != -1:
		if is_instance_valid(effectNodes[getNode]):
			effectNodes[getNode].queue_free()
			effectNodes.erase(effectNodes[getNode])
	refresh_multipliers()
