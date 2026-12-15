@tool
class_name RoomManager
extends Node2D
signal generated

const searchPath : String = "res://assets/roomGen/rooms/roomCFG/"

@onready var posMarker : Marker2D = $posMarker

@export var generateOnReady : bool = false
@export var generationPosition : Vector2 = Vector2.ZERO
@export_group("Conditions")
@export var doRegularCleanup : bool = false
## How many saferooms to generate before cleaning up old rooms.
@export var cleanupInterval : int = 1
@export var trialInterval : int = 14
@export var maxAttempts : int = 32
@export var roomNum : int = 5
@export_group("Overclock Punishment")
@export var punishmentPurgePercent : float = 0.4
@export var punishmentActive : bool = false
@export var punishmentInterval : int = 2
@export var decayTime : float = 1.96
var punishmentTimer : float = 0.0
var punishmentPurge : bool = true
var purgeDecayTime : float = 3.0

var RNG : RandomNumberGenerator
var spaceState : PhysicsDirectSpaceState2D
var drawFill : bool = false
var genDirection : int = 1
var drawshapelist : Array[Rect2]

# {roomCFG : [roomType, zoneRestriction, genChance]}
var roomData : Dictionary[RoomConfiguration, Array] = {}
var validZoneRooms : Array[RoomConfiguration] = []
var validRoomWeights : Array[float] = []
#var trialRoomList : Array[RoomConfiguration] = []
#var exitRoomList : Array[RoomConfiguration] = []
#var saferoomList : Array[RoomConfiguration] = []
#var roomWeights : Array[float] = []
var instantiatedRoomList : Array[Room] = []

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	RNG = GameManager.RNG
	GameManager.roomManager = self
	GameManager.vitalsChanged.connect(get_valid_zone_rooms)
	spaceState = get_world_2d().direct_space_state
	get_roomData()
	get_valid_zone_rooms()
	
	add_commands()
	
	if generateOnReady:
		generate_rooms()

func _physics_process(delta: float) -> void:
	if punishmentActive:
		punishmentTimer += delta
		
		if punishmentTimer >= (purgeDecayTime if punishmentPurge else decayTime) && instantiatedRoomList.size() > 5:
			var wiped : Array[Room]
			punishmentTimer = 0.0
			
			for wipe in (roundi(instantiatedRoomList.size()*punishmentPurgePercent) if punishmentPurge else punishmentInterval):
				if is_instance_valid(instantiatedRoomList[wipe]):
					wiped.append(instantiatedRoomList[wipe])
					instantiatedRoomList[wipe].wipe_punish()
			
			for killed in wiped:
				instantiatedRoomList.erase(killed)
			
			if punishmentPurge: punishmentPurge = false

func add_commands() -> void:
	Console.add_command("generate_rooms", generate_rooms, [], 0, "Calls the RoomManager to start generating rooms")
	Console.add_command("activate_punishment", begin_punishment)

func begin_punishment() -> void:
	for room in instantiatedRoomList:
		room.prep_time_punishment()
	
	punishmentTimer = 0.0
	punishmentPurge = true
	punishmentActive = true

func end_punishment() -> void:
	punishmentActive = false

func roll_room() -> RoomConfiguration:
	if validZoneRooms:
		var filteredValidRooms : Array[RoomConfiguration] = validZoneRooms.duplicate().filter(filter_roomNormals)
		var roomWeights : Array = filteredValidRooms.duplicate().map(func(room : RoomConfiguration): return room.generationChance)
		return filteredValidRooms[RNG.rand_weighted(roomWeights)]
	else:
		return null

func generate_rooms() -> void:
	Console.print_info("Generating rooms... maxAttempts: %d | roomNum: %d, Seed: %d" % [maxAttempts, roomNum, RNG.seed])
	
	cleanup_old_rooms()
	var trialRoomList : Array[RoomConfiguration] = validZoneRooms.duplicate().filter(filter_roomTrials)
	var validNormalRooms : Array[RoomConfiguration] = validZoneRooms.duplicate().filter(filter_roomNormals)
	var totalSuccess : int = 0
	
	for room in roomNum:
		await get_tree().process_frame
		var roomReference : RoomConfiguration
		print(room)
		if room % trialInterval == 0 && room > 0:
			roomReference = trialRoomList[RNG.randi_range(0, trialRoomList.size() - 1)]
			if verify_room_placement(roomReference):
				place_room(roomReference)
				totalSuccess += 1
				continue
		
		var successes : Array[RoomConfiguration] = validNormalRooms.filter(verify_room_placement)
		if !successes.is_empty():
			roomReference = successes[RNG.randi_range(0, successes.size()-1)]
			place_room(roomReference)
			totalSuccess += 1
		else:
			printerr("NO ROOMS????????? SUUCCESS?????? WHAT")
			break
	
	Console.print_info("Generation finished! Rooms placed: %d / %d" % [totalSuccess, roomNum])
	
	place_exit()
	cleanup_room_areas()
	generated.emit()

func place_exit() -> void:
	var filteredExit : Array[RoomConfiguration] = validZoneRooms.duplicate().filter(filter_roomExits)
	var filteredSaferooms : Array[RoomConfiguration] = validZoneRooms.duplicate().filter(filter_roomSaferooms)
	var exitRoom = filteredExit[RNG.randi_range(0, filteredExit.size()-1)]
	var saferoom = filteredSaferooms[RNG.randi_range(0, filteredSaferooms.size()-1)]
	#var calcFinalPos : Vector2 = calculate_final_pos(exitRoom)
	place_room(exitRoom)
	genDirection = (saferoom.forceGenDirection if saferoom.forceGenDirection != 0 else genDirection)
	place_room(saferoom)

func cleanup_room_areas() -> void:
	for room in instantiatedRoomList:
		room.free_generation_object()

func cleanup_old_rooms() -> void:
	var killQueue : Array[Room]
	
	if instantiatedRoomList:
		for room in instantiatedRoomList:
			if !is_instance_valid(room):
				killQueue.append(room)
			else:
				room.cleanupOrder -= 1
				if room.cleanupOrder <= 0:
					killQueue.append(room)
					room.wipe()
	
	for room in killQueue:
		instantiatedRoomList.erase(room)

func verify_room_placement(room : RoomConfiguration) -> bool:
	var calcFinalPos : Vector2 = Vector2.ZERO
	calcFinalPos = calculate_final_pos(room)
	var physicsQuery = set_query_data(room, calcFinalPos)
	
	var result = spaceState.intersect_shape(physicsQuery)
	return result.is_empty()

func set_query_data(roomReference : RoomConfiguration, calculated : Vector2) -> PhysicsShapeQueryParameters2D:
	var query : PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	var queryShape : RectangleShape2D = RectangleShape2D.new()
	query.collision_mask = 1 << 9
	
	#shape setting
	queryShape.size = roomReference.roomSize
	query.shape = queryShape
	query.collide_with_areas = true
	query.collide_with_bodies = false
	
	#set pos
	if genDirection == 1:
		query.transform.origin = to_global(posMarker.position) + (calculated)# if genDirection == 1 else -calculated)
	else:
		query.transform.origin = to_global(posMarker.position) + (calculated)# if genDirection == 1 else -calculated)
	
	return query

func calculate_final_pos(roomReference : RoomConfiguration) -> Vector2:
	if genDirection == 1:
		return Vector2(roomReference.roomSize.x/2, -roomReference.roomSize.y/2) + Vector2(roomReference.customMargin.x, roomReference.customMargin.y)
	else:
		return Vector2(-roomReference.roomSize.x/2, -roomReference.roomSize.y/2) + Vector2(-roomReference.customMargin.x, roomReference.customMargin.y)

func place_room(data : RoomConfiguration) -> void:
	var instance : Room = data.roomScene.instantiate()
	instance.global_position = posMarker.position - data.roomEnterPosition# * genDirection
	if data.roomType == 3:
		instance.cleanupOrder = 5
	else:
		instance.cleanupOrder = cleanupInterval
	
	if genDirection == -1:
		instance.scale.x = -1
	add_child(instance)
	instantiatedRoomList.append(instance)
	
	posMarker.global_position = instance.linkObj.global_position
	if data.flipGeneration:
		genDirection = -genDirection
		#if doRegularCleanup:
			#cleanup_room_areas()

func get_roomData() -> void:
	var search := DirAccess.open(searchPath)
	var files := search.get_files()
	for file in files:
		var loadCheck = load(searchPath + "/" + file)
		
		if loadCheck is RoomConfiguration:
			roomData[loadCheck as RoomConfiguration] = [loadCheck.roomType, loadCheck.zoneRestriction, loadCheck.generationChance]
		else:
			loadCheck.free()

func get_valid_zone_rooms() -> void:
	if roomData.values():
		for data in roomData:
			if data.zoneRestriction <= GameManager.gameZone:
				validZoneRooms.append(data)
				validRoomWeights.append(data.generationChance)

func filter_roomSaferooms(room : RoomConfiguration) -> bool:
	if room.roomType == 3:
		return true
	else: return false
	
func filter_roomExits(room : RoomConfiguration) -> bool:
	if room.roomType == 2:
		return true
	else: return false

func filter_roomTrials(room : RoomConfiguration) -> bool:
	if room.roomType == 1:
		return true
	else: return false

func filter_roomNormals(room : RoomConfiguration) -> bool:
	if room.roomType == 0:
		return true
	else: return false

func _draw() -> void:
	for i in drawshapelist:
		draw_rect(i, Color.RED, drawFill)
	drawshapelist.clear()
