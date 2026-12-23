class_name TerminalObject
extends Interactable

@onready var menu : PackedScene = preload("res://menus/in-game/terminal_menu.tscn")

@export var sandbox : bool = false
@export var shopOrder : Array[int] = [0,1]
@export var selectionAmount : int = 4
@export var starterRerolls : int = 2
@export var terminalSelection : Array[TerminalSelection]
@export var upgradeSelection : Array[UpgradeSelection]

var curReroll : int = 0
var availableMods : Array[TerminalSelection]
var availableUpgrades : Array[UpgradeSelection]
var curShop : int = 0
var selectedItems : Array[TerminalSelection]

func _ready() -> void:
	roll_mods()
	if sandbox:
		shopOrder.clear()
		for i in 1028:
			shopOrder.append(-1)
	
	curReroll = starterRerolls + GameManager.rerollBonus

func roll_mods() -> void:
	#var selected : TerminalSelection
	availableMods = GameManager.modFiles.values().duplicate()
	terminalSelection.clear()
	
	var validMods = availableMods.filter(verify_selection)
	validMods.shuffle()
	
	for slot in mini(validMods.size(), selectionAmount):
		var selected = validMods[slot]
		terminalSelection.append(selected)

func roll_upgrades() -> void:
	#var selected : TerminalSelection
	availableUpgrades = GameManager.upgradeFiles.values().duplicate()
	upgradeSelection.clear()
	
	var validUpgrds = availableUpgrades.filter(verify_selection)
	validUpgrds.shuffle()
	
	for slot in mini(validUpgrds.size(), selectionAmount):
		var selected = validUpgrds[slot]
		upgradeSelection.append(selected)

func verify_selection(selection : TerminalSelection) -> bool:
	var isValid : bool = true
	var getDataName : String = selection.dataName
	var getDependencies : Array = selection.dependencies
	var getExclusives : Array = selection.exclusiveWith
	
	if selection is UpgradeSelection:
		if !getDependencies.is_empty():
			for mod in getDependencies:
				if !GameManager.gameMods.has(mod) && !GameManager.gameUpgrades.has(mod):
					isValid = false
		
		if !getExclusives.is_empty():
			for mod in getExclusives:
				if GameManager.gameUpgrades.has(mod):
					isValid = false
		
		if GameManager.upgrdTrack.has(getDataName):
			var getArray : Array = GameManager.upgrdTrack[getDataName]
			
			if getArray[0] >= selection.maxStack:
				isValid = false
	else:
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
	
	if selection.hideFromShop:
		isValid = false
	
	return isValid

func _interacted(object : Player) -> void:
	if disabled:
		return
	super(object)
	
	var menuChild = menu.instantiate()
	menuChild.parentObject = self
	menuChild.sandbox = sandbox
	menuChild.quit.connect(reset_player.bind(object))
	GameManager.sceneCanvas.add_child.call_deferred(menuChild)
	object.stateMachine.change_state(object.stateMachine.currentState, "static")

func reset_player(player : Player) -> void:
	player.stateMachine.change_state(player.stateMachine.currentState, player.stateMachine.initialState.name)
