#@icon("res://assets/roomGen/RoomConfiguration.svg")
class_name TerminalSelection
extends Resource

@export var hideFromShop : bool = false
@export_category("Appearance")
@export var selectionIcon : Texture2D
@export var titleLine : int = 0
@export var descriptionLine : int = 0

@export_category("Identity")
@export var dataName : String
@export var maxStack : int = 1
@export var minLevel : int = 0
## Case-sensitive dataName
@export var dependencies : Array[String]
## Case-sensitive dataName
@export var exclusiveWith : Array[String]

func get_text() -> Array[int]:
	return [titleLine, descriptionLine]
