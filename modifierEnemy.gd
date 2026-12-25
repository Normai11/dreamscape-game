class_name ModifierEnemy
extends Node

#@export_enum("Scene Parent", "Canvas Node", "SubViewport") var path = 0
var modAddons : Array[String]
var dataName : String
#@export var maxStack : int = 1
@export var paused : bool = false
@export var playerReference : Player

var curStack : int = 1
var validMods : Array[String]

func _mod_reset() -> void:
	print("%s reset" % dataName)
	for mod in GameManager.gameMods:
		if modAddons.has(mod):
			validMods.append(mod)

func _mod_cleanup() -> void:
	print("cleaned up %s" % dataName)
	queue_free()

func _process(delta: float) -> void:
	paused = GameManager.isSaferoom
