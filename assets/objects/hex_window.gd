class_name HexWindow
extends Control
signal closeWindow

enum ratios {
	ONE_TO_ONE = 0,
	ONE_TO_TWO = 1,
	TWO_TO_ONE = 2,
	DOUBLE = 3
}

const baseWindowSize : float = 400.0

@onready var visual : NinePatchRect = $NinePatchRect
@onready var flora : PackedScene = preload("res://assets/mods/hexFlora.tscn")

@export var playerReference : Player
@export var shrinkCurve : Curve
@export var expireTime : float = 1.0
@export var windowRatio : ratios = ratios.ONE_TO_ONE
@export var shakeRange : float = 15.0
@export var shakeInterval : float = 0.3333
@export var slideSpeed : float = 2.74
@export var isFlora : bool = false

var slideDirection : Vector2 = Vector2(1.0, 0.3)
var shakeTimer : float = 0.0
var windowIndex : int = 0
var curTimer : float = 0.0
var mouseOver : bool = false
var closed : bool = false
var origin : Vector2 = Vector2.ZERO

func _ready() -> void:
	visual.mouse_entered.connect(set_mouseOver.bind(true))
	visual.mouse_exited.connect(set_mouseOver.bind(false))
	
	match windowRatio:
		ratios.ONE_TO_ONE:
			visual.size = Vector2(baseWindowSize, baseWindowSize)
			#pivot_offset_ratio = Vector2(0.0, 0.0)
		ratios.ONE_TO_TWO:
			visual.size = Vector2(baseWindowSize, baseWindowSize*1.5)
			#pivot_offset_ratio = Vector2(0.0, 1)
		ratios.TWO_TO_ONE:
			visual.size = Vector2(baseWindowSize*1.5, baseWindowSize)
			#pivot_offset_ratio = Vector2(1, 0.0)
		ratios.DOUBLE:
			visual.size = Vector2(baseWindowSize*1.5, baseWindowSize*1.5)
			#pivot_offset_ratio = Vector2(1, 1)
	visual.position = -Vector2(visual.size.x, visual.size.y)/2
	visual.pivot_offset = visual.size/2
	origin = visual.position
	
	if isFlora:
		modulate = Color("ff52c4")
	slideDirection = Vector2(GameManager.RNG.randf_range(-1.0, 1.0),GameManager.RNG.randf_range(-1.0, 1.0))

func _process(delta: float) -> void:
	#if shrinkCurve:
		#var time = clamp(curTimer / expireTime, 0.0, 1.0)
		#var curveValue = shrinkCurve.sample(time)
		##print(curveValue)
		#scale = Vector2.ONE * curveValue
	
	#if curTimer >= expireTime:
		#close(false)
	
	if !closed:
		if GameManager.gameUpgrades.has("hexSwipe"):
			if mouseOver && Input.is_action_pressed("LMB"):
				closeWindow.emit(self)
		elif (mouseOver && Input.is_action_just_pressed("LMB")):
			closeWindow.emit(self)
	
	if GameManager.gameMods.has("hexBounce"):
		position += slideDirection * slideSpeed
		bounce_screen()
	else:
		shakeTimer += delta
		if shakeTimer >= 0.3:
			shakeTimer = 0.0
			visual.position = origin + Vector2(randf_range(-shakeRange, shakeRange), randf_range(-shakeRange, shakeRange))

func set_mouseOver(value : bool) -> void:
	mouseOver = value

func bounce_screen() -> void:
	var getScreenSize : Vector2 = get_window().get_visible_rect().size
	var getExtents : Vector2 = visual.get_global_rect().size
	
	if position.x + getExtents.x/2 >= getScreenSize.x:
		slideDirection.x *= -1
	elif position.x - getExtents.x/2 <= 0:
		slideDirection.x *= -1
	
	if position.y + getExtents.y/2 >= getScreenSize.y:
		slideDirection.y *= -1
	elif position.y - getExtents.y/2 <= 0:
		slideDirection.y *= -1

func close() -> void:
	if isFlora:
		var scene = flora.instantiate()
		scene.playerReference = playerReference
		scene.position = self.position
		GameManager.sceneCanvas.add_child(scene)
	closed = true
	queue_free()
