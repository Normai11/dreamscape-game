extends Control

@onready var text : RichTextLabel = $Text

@export var boxOffset : Vector2 = Vector2(15, 15)

var flipPosition : bool = false

func _ready() -> void:
	visible = false

func _process(delta: float) -> void:
	var getScreenSize : Vector2 = get_window().get_visible_rect().size
	var getExtents : Vector2 = text.get_global_rect().size
	var truePosition : Vector2
	truePosition = get_window().get_mouse_position() + boxOffset
	global_position = truePosition
	if flipPosition:
		position.x = truePosition.x - getExtents.x - boxOffset.x*2
	
	if truePosition.x + getExtents.x >= getScreenSize.x:
		truePosition.x = getScreenSize.x - getExtents.x
		if !flipPosition:
			flipPosition = true
	elif truePosition.x + getExtents.x/100 <= 0.0:
		truePosition.x = 1.0
	else:
		flipPosition = false

func resize_box() -> void:
	text.autowrap_mode = TextServer.AUTOWRAP_OFF
	text.size = Vector2.ZERO
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.position = Vector2.ZERO

func hide_box() -> void:
	visible = false

func set_text(textArray : Array[int]) -> void:
	var lang = DataStore.languageLines
	var header = lang[textArray[0]][0]
	var desc = lang[textArray[1]][0]
	text.text = "%s\n%s" % [header, desc]
	resize_box()
	visible = true
