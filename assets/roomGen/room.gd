class_name Room
extends Node2D

#@export var roomConfiguration : RoomConfiguration
@export var roomSize : Vector2
@export var roomMargin : Vector2
@export var generationDetectArea : Area2D
@export var deleteObjects : bool = true
@export var editorObjects : Array[Node]
@export var linkObj : Marker2D
@export var hijackSpawnLine : Array[Line2D]

var cleanupOrder : int = 0

func _ready() -> void:
	if deleteObjects:
		for obj in editorObjects:
			obj.queue_free()
	
	#Console.add_command("kissMeAss", prep_time_punishment)
	#if roomConfiguration.flipGeneration:
		#scale.x = -1

func prep_time_punishment() -> void:
	if generationDetectArea:
		generationDetectArea.set_collision_mask_value(2, true)
		generationDetectArea.set_deferred("monitoring", true)
		print("%s geared for punishment" % self.name)

func free_generation_object() -> void:
	if generationDetectArea:
		generationDetectArea.set_deferred("monitorable", false)

func wipe() -> void:
	queue_free()

func wipe_punish() -> void:
	if generationDetectArea.has_overlapping_bodies():
		var getPlayer = generationDetectArea.get_overlapping_bodies()[0]
		if getPlayer is Player:
			print("player is DEAD.")
	queue_free()
