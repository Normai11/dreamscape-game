class_name TerminalObject
extends Interactable

@onready var menu : PackedScene = preload("res://menus/in-game/terminal_menu.tscn")

@export var sandbox : bool = false
@export var shopOrder : Array[int] = [0,1]
@export var terminalSelection : Array[TerminalSelection]
@export var upgradeSelection : Array[TerminalSelection]

var availableMods : Array[TerminalSelection]
var availableUpgrades : Array[TerminalSelection]
var curShop : int = 0
var selectedItems : Array[TerminalSelection]

func _ready() -> void:
	roll_mods()
	if sandbox:
		shopOrder.clear()
		for i in 128:
			shopOrder.append(0)
			shopOrder.append(1)

func roll_mods() -> void:
	var selected : TerminalSelection
	availableMods = GameManager.modFiles.duplicate()
	terminalSelection.clear()
	for shopSlot in clamp(availableMods.size(), 1, 4):
		selected = availableMods[randi_range(0, availableMods.size() - 1)]
		terminalSelection.append(selected)
		availableMods.erase(selected)

func roll_upgrades() -> void:
	var selected : TerminalSelection
	availableUpgrades = GameManager.upgradeFiles.duplicate()
	upgradeSelection.clear()
	for shopSlot in clamp(availableUpgrades.size(), 1, 4):
		selected = availableUpgrades[randi_range(0, availableUpgrades.size() - 1)]
		upgradeSelection.append(selected)
		availableUpgrades.erase(selected)

func verify_selection(selection : TerminalSelection) -> void:
	if selection is ModifierSelection:
		pass

func _interacted() -> void:
	super()
	
	var menuChild = menu.instantiate()
	menuChild.parentObject = self
	menuChild.sandbox = sandbox
	GameManager.sceneCanvas.add_child.call_deferred(menuChild)
