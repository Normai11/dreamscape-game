#@icon("res://assets/roomGen/RoomConfiguration.svg")
class_name ModifierSelection
extends TerminalSelection

@export var instanceScene : PackedScene
@export_enum("Scene Parent", "Canvas Node", "SubViewport") var instantiatePath = 0
