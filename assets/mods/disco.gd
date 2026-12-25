extends ModifierEnemy

@onready var body : Node2D = $"."
@onready var beam : PackedScene = preload("res://assets/objects/disco_beam.tscn")

@export var screenOrigin : Vector2 = Vector2(1000, 100)
@export var screenRange : Vector2 = Vector2(150, 1000)
@export var stackMultiplier : float = 1.56
@export var appearInterval : float = 20.37
@export var dropDuration : float = 0.667
@export var fireCount : int = 3
@export var fireCooldown : float = 0.74
@export var beamNumber : int = 4
@export var beamLength : float = 2500.0
@export var beamExpiry : float = 0.77
@export var shiftDir : int = 1

var realExpireLength : float = 0.77
var realBeamNumber : int = 4
var realFireCount : int = 3
var realAppearInterval : float = 20.37
var curState : int = 0
var beamsFired : int = 0
var stateTimer : float = 0.0
var targetPos : float = 0.0
var firedBeams : Array[Node2D] = []

func _mod_reset() -> void:
	super()
	
	if GameManager.modTrack.has("discoAdd"):
		realBeamNumber = beamNumber + GameManager.modTrack["discoAdd"][0]
	
	body.position = screenOrigin
	targetPos = screenRange.y
	realAppearInterval = appearInterval - ((curStack - 1) * stackMultiplier)
	stateTimer = realAppearInterval
	realFireCount = fireCount + (curStack - 1)
	realExpireLength = beamExpiry - ((curStack - 1) * stackMultiplier)
	beamsFired = 0
	curState = 0
	kill_beams()

func _mod_cleanup() -> void:
	#_mod_reset()
	if !firedBeams.is_empty():
		for firedBeam in firedBeams:
			firedBeam.queue_free()
	super()

func _ready() -> void:
	_mod_reset()
	add_commands()

func _process(delta: float) -> void:
	super(delta)
	if paused:
		return
	
	stateTimer -= delta
	body.position.x = lerp(body.position.x, targetPos, 0.05)
	
	match curState:
		0:
			body.modulate.a = 0.33
			if stateTimer <= 0:
				stateTimer = dropDuration
				curState = 1
				kill_beams()
		1:
			#do dropping sequence or whatever
			body.modulate.a = 1
			if stateTimer <= 0:
				curState = 2
		2: # CHECK state
			if stateTimer <= 0:
				if beamsFired < realFireCount:
					stateTimer = fireCooldown/2
					shift_position()
					curState = 3
				else:
					if GameManager.modTrack.has("discoBomb"):
						summon_beam_bomb()
					stateTimer = realAppearInterval
					beamsFired = 0
					curState = 0
		3: # SHIFT state
			if stateTimer <= 0:
				stateTimer = fireCooldown/2
				summon_beam()
				beamsFired += 1
				curState = 4
		4: # FIRE state
			if stateTimer <= 0:
				curState = 2

func add_commands() -> void:
	Console.add_command("set_disco_beamNumber", set_disco_beamNumber, ["int"], 1, "Sets the number of beams that shoot out per shot fired")
	Console.add_command("set_disco_time", set_disco_timer, ["float"], 1, "Sets current state's timer")

func shift_position(customX : float = -1000.0) -> void:
	var randPos : float = GameManager.RNG.randf_range(screenRange.x, screenRange.y)
	if customX != -1000.0:
		shiftDir = (sign(targetPos - customX) if sign(targetPos - customX) != 0.0 else 1)
		targetPos = customX
	else:
		shiftDir = (sign(targetPos - randPos) if sign(targetPos - randPos) != 0.0 else 1)
		targetPos = randPos
	
	if $AnimationPlayer.is_playing():
		$AnimationPlayer.stop()
	$AnimationPlayer.play("spin")
	$body.flip_h = (true if shiftDir == -1 else false)

func summon_beam() -> void:
	var spawn = beam.instantiate()
	
	spawn.beamNumber = realBeamNumber
	spawn.beamLength = beamLength
	spawn.beamDirection = (true if GameManager.RNG.randi_range(0, 1) == 1 else false)
	spawn.beamAngle = GameManager.RNG.randf_range(0.0, 350.0)
	spawn.global_position = get_2D_position()
	
	firedBeams.append(spawn)
	get_tree().current_scene.add_child(spawn)

func summon_beam_bomb() -> void:
	var spawn = beam.instantiate()
	
	spawn.beamNumber = realBeamNumber
	spawn.beamLength = beamLength
	spawn.beamDirection = (true if GameManager.RNG.randi_range(0, 1) == 1 else false)
	spawn.beamAngle = GameManager.RNG.randf_range(0.0, 350.0)
	spawn.expireTimer = 1.3
	spawn.global_position = playerReference.global_position
	
	firedBeams.append(spawn)
	get_tree().current_scene.add_child(spawn)

func kill_beams() -> void:
	for shot in firedBeams:
		shot.queue_free()
	firedBeams.clear()

func get_2D_position() -> Vector2:
	var screenPos: Vector2 = body.get_global_transform_with_canvas().origin
	
	var worldTransform: Transform2D = get_tree().current_scene.get_viewport().get_canvas_transform().affine_inverse()
	var worldPos: Vector2 = worldTransform * screenPos# + Vector2(120, 130)
	return worldPos

func set_disco_beamNumber(num : String) -> void:
	beamNumber = int(num)
	Console.print_info("Set Disco beam amount to %d" % beamNumber)

func set_disco_timer(time : String) -> void:
	stateTimer = float(time)
	Console.print_info("Set Disco stateTimer (state=%s) to %s." % [curState, time])
