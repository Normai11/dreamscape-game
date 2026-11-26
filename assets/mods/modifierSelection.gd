#@icon("res://assets/roomGen/RoomConfiguration.svg")
class_name ModifierSelection
extends Resource

@export_category("Appearance")
@export var modifierIcon : Texture2D
@export var titleLine : int = 0
@export var descriptionLine : int = 0

@export_category("Identity")
@export var instanceScene : PackedScene
@export_enum("Scene Parent", "Canvas Node", "SubViewport") var instantiatePath = 0
@export var dataName : String
@export var maxStack : int = 1
@export var addons : Array[String] = []
