extends ModifierEnemy

@onready var frame : PackedScene = preload("res://assets/objects/shooter_bullet.tscn")

@export var appearInterval : float = 14.0
@export var stackMultiplier : float = 1.23
@export var frameSize : Vector2 = Vector2(140, 140)
@export var frameIntroTime : float = 0.8
@export var frameTrackTime : float = 3.0
@export var frameShootTime : float = 0.77

var curState : int = 0
var curTimer : float = 0.0
var encounterDuration : float
var realAppearInterval : float
var realFrameSize : Vector2
var existingFrames : Array[Node2D]

func _mod_reset() -> void:
	encounterDuration = frameIntroTime + frameShootTime + frameTrackTime
	realAppearInterval = appearInterval - ((curStack - 1) * stackMultiplier)
	realFrameSize = frameSize
	if GameManager.gameMods.has("snapPortrait"):
		realFrameSize.y *= 1.5
	if GameManager.gameMods.has("snapLandscape"):
		realFrameSize.x *= 1.5
	
	curTimer = 0.0
	curState = 0
	clean_frames()

func _saferoom(entered : bool) -> void:
	super(entered)
	clean_frames()

func _ready() -> void:
	_mod_reset()

func _process(delta: float) -> void:
	super(delta)
	if paused:
		return
	
	match curState:
		0:
			curTimer += delta
			if curTimer >= realAppearInterval:
				curTimer = 0.0
				curState = 1
				spawn_frame()
		1:
			curTimer += delta
			if curTimer >= encounterDuration:
				curTimer = 0.0
				curState = 0

func spawn_frame() -> void:
	var frameNode = frame.instantiate()
	
	frameNode.introTimer = frameIntroTime
	frameNode.trackTimer = frameTrackTime
	frameNode.shootTimer = frameShootTime
	frameNode.playerReference = playerReference
	frameNode.frameSize = realFrameSize
	existingFrames.append(frameNode)
	
	get_tree().current_scene.add_child(frameNode)

func clean_frames() -> void:
	for obj in existingFrames:
		if is_instance_valid(obj):
			obj.queue_free()
	existingFrames.clear()
