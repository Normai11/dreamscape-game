class_name EffectManager
extends Node

@export var effectNodes : Array[StatusEffect]
@export var totalWalkspdMult : float = 1.0
@export var totalRunspdMult : float = 1.0
@export var totalAccelMult : float = 1.0
@export var totalDecelMult : float = 1.0
## Effects gravity, not jump height.
@export var totalJumpMult : float = 1.0
@export var totalMaxHealth : int = 1

func add_commands() -> void:
	Console.add_command("add_test_effect", test_add_effect)

func test_add_effect() -> void:
	var testEffect = StatusEffect.new()
	testEffect.configure_effect(2, 1.2, 5.0)
	add_child(testEffect)

func _ready() -> void:
	add_commands()
