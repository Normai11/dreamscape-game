extends ModifierEnemy

@onready var body : Node2D = $"."
@onready var window : PackedScene = preload("res://assets/objects/hex_window.tscn")

@export var stackMultiplier : float = 1.11
@export var appearInterval : float = 13.28
@export var windowExpireTimer : float = 2.0
@export var windowCount : int = 2
@export var windowBounds : Vector4 = Vector4(130, 1012, 130, 512)

var realExpireTimer : float = 2.0
var realAppearInterval : float = 13.28
var realWindowCount : int = 2
var hexState : int = 0
var curTimer : float = 0.0
var windowChildren : Array[HexWindow] = []

func _mod_reset() -> void:
	super()
	if !windowChildren.is_empty():
		for child in windowChildren:
			child.close()
		windowChildren.clear()
	realAppearInterval = appearInterval - ((curStack - 1) * stackMultiplier)
	if GameManager.gameMods.has("hexBounce"):
		realAppearInterval += stackMultiplier*2
		realExpireTimer += stackMultiplier/2
	realWindowCount = windowCount + (curStack - 1)
	curTimer = realAppearInterval
	hexState = 0

func _mod_cleanup() -> void:
	_mod_reset()
	super()

func _saferoom(entered : bool) -> void:
	super(entered)
	if !windowChildren.is_empty():
		for child in windowChildren:
			child.close()
		windowChildren.clear()

func _ready() -> void:
	_mod_reset()
	add_commands()

func add_commands() -> void:
	Console.add_command("set_hex_timer", set_timer, ["float"], 1)

func _process(delta: float) -> void:
	super(delta)
	if paused:
		return
	
	for child in windowChildren:
		child.curTimer = curTimer
	
	match hexState:
		0:
			curTimer -= delta
			
			if curTimer <= 0:
				curTimer = 0
				for count in realWindowCount:
					if count == realWindowCount - 1:
						if GameManager.gameMods.has("hexFlora"):
							spawn_window(true)
						else:
							spawn_window()
					else:
						spawn_window()
				hexState = 1
		1:
			curTimer += delta
			
			if Input.is_action_just_pressed("closeHexWindow"):
				if !windowChildren.is_empty():
					clear_window(windowChildren[0])
			
			if curTimer >= windowExpireTimer:
				curTimer = realAppearInterval
				hexState = 0
				if !windowChildren.is_empty():
					if windowChildren.size() < 2 && windowChildren[0].isFlora:
						pass
					else:
						playerReference.damage_player()
					
					for child in windowChildren:
						child.close()
					windowChildren.clear()

func spawn_window(flora : bool = false) -> void:
	var instance : HexWindow = window.instantiate()
	
	instance.position = Vector2(GameManager.RNG.randf_range(windowBounds.x, windowBounds.y), GameManager.RNG.randf_range(windowBounds.z, windowBounds.w))
	instance.expireTime = windowExpireTimer
	instance.windowRatio = GameManager.RNG.randi_range(0, HexWindow.ratios.size()-1) as HexWindow.ratios
	instance.windowIndex = windowChildren.size()
	instance.closeWindow.connect(clear_window)
	instance.isFlora = flora
	instance.playerReference = playerReference
	
	get_parent().add_child(instance)
	windowChildren.append(instance)

func clear_window(object : HexWindow) -> void:
	windowChildren.erase(object)
	object.close()
	if windowChildren.is_empty():
		print("pass")

func set_timer(time : String) -> void:
	curTimer = float(time)
