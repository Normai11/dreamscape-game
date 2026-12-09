class_name TerminalObject
extends Interactable

@onready var menu : PackedScene = preload("res://menus/in-game/terminal_menu.tscn")

@export var sandbox : bool = false
@export var shopOrder : Array[int] = [0,1]
@export var selectionAmount : int = 4
@export var starterRerolls : int = 2
@export var terminalSelection : Array[TerminalSelection]
@export var upgradeSelection : Array[TerminalSelection]

var curReroll : int = 0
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
	
	curReroll = starterRerolls + GameManager.rerollBonus

func roll_mods() -> void:
	#var selected : TerminalSelection
	availableMods = GameManager.modFiles.duplicate()
	terminalSelection.clear()
	
	var validMods = availableMods.filter(verify_selection)
	validMods.shuffle()
	
	for slot in mini(validMods.size(), selectionAmount):
		var selected = validMods[slot]
		terminalSelection.append(selected)

func roll_upgrades() -> void:
	var selected : TerminalSelection
	availableUpgrades = GameManager.upgradeFiles.duplicate()
	upgradeSelection.clear()
	for shopSlot in clamp(availableUpgrades.size(), 1, 4):
		selected = availableUpgrades[randi_range(0, availableUpgrades.size() - 1)]
		upgradeSelection.append(selected)
		availableUpgrades.erase(selected)

func verify_selection(selection : TerminalSelection) -> bool:
	var isValid : bool = true
	var getDataName : String = selection.dataName
	var getDependencies : Array = selection.dependencies
	var getExclusives : Array = selection.exclusiveWith
	
	if selection.hideFromShop:
		isValid = false
	
	if !getDependencies.is_empty():
		for mod in getDependencies:
			if !GameManager.gameMods.has(mod):
				isValid = false
	
	if !getExclusives.is_empty():
		for mod in getExclusives:
			if GameManager.gameMods.has(mod):
				isValid = false
	
	if GameManager.modTrack.has(getDataName):
		var getArray : Array = GameManager.modTrack[getDataName]
		
		if getArray[0] >= selection.maxStack:
			isValid = false
	
	return isValid

func _interacted() -> void:
	super()
	
	var menuChild = menu.instantiate()
	menuChild.parentObject = self
	menuChild.sandbox = sandbox
	GameManager.sceneCanvas.add_child.call_deferred(menuChild)
