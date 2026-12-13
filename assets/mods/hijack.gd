extends Node2D

@onready var enabler : VisibleOnScreenNotifier2D = $Enabler
@onready var roomDetect : Area2D = $roomDetect
@onready var playerDetect : RayCast2D = $playerDetect

@export var roomParent : Room
@export var playerReference : Player
@export var maxRange : Vector2 = Vector2(500, 500)
@export var killTime : float = 1.63

var roomFlipped : bool = false
var curState : int
var curTimer : float = 0.0

func _ready() -> void:
	if get_parent() is Room:
		roomParent = get_parent()
		if roomParent.scale.x == -1:
			roomFlipped = true
		
		roomDetect.get_child(0).shape.size = roomParent.roomSize
		roomDetect.global_position = roomParent.global_position + (roomParent.roomSize/2) + roomParent.roomMargin
		playerDetect.global_position = pick_spawn_position(roomParent.hijackSpawnLine)
		playerDetect.global_position.y -= 150
		
		if roomFlipped:
			roomDetect.scale.x *= -1
			roomDetect.global_position.x = roomParent.global_position.x + (roomParent.roomSize.x/-2) + -roomParent.roomMargin.x
		#scale.x = roomParent.scale.x
	
	#playerReference = get_tree().current_scene.find_child("Player")
	
	enabler.rect = Rect2(maxRange/-2, maxRange)

func _physics_process(delta: float) -> void:
	playerDetect.target_position = -(playerDetect.global_position - playerReference.global_position)
	playerDetect.target_position.x *= (-1 if roomFlipped else 1)
	
	var getPlayer = playerDetect.get_collider()
	var getRoom = roomDetect.get_overlapping_bodies()
	if !roomDetect.has_overlapping_bodies():
		getRoom = [null]
	
	match curState:
		0:
			if playerDetect.is_colliding() && getRoom[0] is Player:
				if getPlayer is Player:
					curState = 1
		1:
			curTimer += delta
			
			if getRoom[0] is Player:
				if curTimer >= killTime:
					playerReference.damage_player()
					queue_free()
			else:
				queue_free()

func pick_spawn_position(lines : Array[Line2D]) -> Vector2:
	var randPoint : Array[Vector2]
	
	for spawnLine in lines:
		var pointCount : int = spawnLine.get_point_count()
		if pointCount < 2:
			randPoint.append(spawnLine.to_global(spawnLine.get_point_position(0)))
		else:
			var idx : int = GameManager.RNG.randi_range(0, pointCount - 2)
			var point1 : Vector2 = spawnLine.get_point_position(idx)
			var point2 : Vector2 = spawnLine.get_point_position(idx + 1)
			
			randPoint.append(spawnLine.to_global(point1.lerp(point2, randf())))
	if randPoint == []:
		printerr("randPoint array is empty - invalid Hijack spawn. Freeing Hijack")
		queue_free()
		return Vector2.ZERO
	
	return randPoint[GameManager.RNG.randi_range(0, randPoint.size()-1)]
