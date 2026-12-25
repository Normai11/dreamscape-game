extends ModifierEnemy

@onready var hijack : PackedScene = preload("res://assets/mods/hijack.tscn")

@export var roomManager : RoomManager
@export var appearRange : Vector2i = Vector2i(4, 9)
@export var stackMultiplier : float = 0.78

var realAppearRange : Vector2i

func _mod_reset() -> void:
	var getRoomManager = get_tree().current_scene.find_child("roomManager")
	
	if getRoomManager:
		roomManager = getRoomManager
		roomManager.generated.connect(spawn_hijacks)
	else:
		queue_free()
		printerr("RoomManager not found! Freeing Hijack")
	
	realAppearRange = appearRange - (Vector2i.ONE * roundi((curStack - 1) * stackMultiplier))

func _mod_cleanup() -> void:
	if roomManager:
		roomManager.generated.disconnect(spawn_hijacks)
	super()

func spawn_hijacks() -> void:
	var roomSet : Array[Room] = roomManager.instantiatedRoomList.duplicate()
	var canContinue : bool = true
	
	var idx : int = 0
	while canContinue:
		var randInterval : int = GameManager.RNG.randi_range(appearRange.x, appearRange.y)
		if idx + randInterval <= roomSet.size() - 4:
			idx += randInterval
			
			var spawn = hijack.instantiate()
			spawn.playerReference = playerReference
			
			roomSet[idx].add_child.call_deferred(spawn)
		else:
			canContinue = false
		
		await get_tree().process_frame
	
