extends Control

@onready var cdTimer : Timer = $switchCooldown
@onready var modbutton : PackedScene = preload("res://menus/in-game/modSelectButton.tscn")
@onready var container : VBoxContainer = $ScrollContainer/modContainer

@export var rerollDetails : TerminalSelection
@export var sandbox : bool = true
@export var modList : Array[modifierButton]
@export var parentObject : TerminalObject

var modQueue : Array[String] = []
var selectedMod : modifierButton = null
var selectedOrigin : Vector2 = Vector2.ZERO

func _on_button_4_pressed() -> void:
	#for mod in modQueue:
		#GameManager.add_mod(mod)
	GameManager.refresh_mods()
	queue_free()

func debugaddline(text : String) -> void:
	$Label.text = $Label.text + "\n%s" % text

func _ready() -> void:
	if parentObject.curShop > parentObject.shopOrder.size() - 1:
		for item in parentObject.selectedItems:
			var button : modifierButton = modbutton.instantiate()
			button.associatedModSelection = item
			button.isDisplay = true
			container.add_child(button)
		
		container.add_theme_constant_override("separation", 5)
		return
	
	if sandbox:
		sandbox_selections()
	else:
		if parentObject.shopOrder[parentObject.curShop] == 0:
			add_selections(parentObject.terminalSelection)
		else:
			add_selections(parentObject.upgradeSelection)

func add_selections(selectionArray : Array) -> void:
	for mod in selectionArray:
		var button : modifierButton = modbutton.instantiate()
		button.associatedModSelection = mod
		button._modSelected.connect(handle_modSelection_selected)
		container.add_child(button)
		modList.append(button)
	
	if parentObject.curReroll > 0:
		add_reroll_selection()

func add_reroll_selection() -> void:
	var button : modifierButton = modbutton.instantiate()
	button.associatedModSelection = rerollDetails
	button._modSelected.connect(handle_modSelection_selected)
	button.propertyParent = parentObject
	button.displayProperty = &"curReroll"
	container.add_child(button)
	modList.append(button)

func _process(_delta: float) -> void:
	for obj in modList:
		if selectedMod != obj:
			obj.position.x = lerp(obj.position.x, 25.0, 0.3)
	if selectedMod:
		selectedMod.position.x = lerp(selectedMod.position.x, selectedOrigin.x + 50, 0.3)

func handle_modSelection_selected(object : modifierButton) -> void:
	if object == selectedMod:
		selectedMod = null
	else:
		selectedMod = object
		selectedOrigin = selectedMod.position

func confirm_selection() -> void:
	if selectedMod == null:
		return
	if selectedMod.displayProperty == &"curReroll":
		reroll_selection()
		return
	
	modQueue.append(selectedMod.associatedModSelection.dataName)
	debugaddline(selectedMod.associatedModSelection.dataName)
	parentObject.selectedItems.append(selectedMod.associatedModSelection)
	selectedMod.position.x = 48.0
	
	for obj in modList:
		if selectedMod != obj:
			obj.queue_free()
	modList.clear()
	cdTimer.start()
	
	#if parentObject.shopOrder[parentObject.curShop] == 0:
	GameManager.add_mod(selectedMod.associatedModSelection)
	
	parentObject.curShop += 1

func sandbox_selections() -> void:
	var allMods = GameManager.modFiles.values().duplicate()
	allMods.append_array(GameManager.upgradeFiles.values().duplicate())
	
	for mod in allMods:
		var button : modifierButton = modbutton.instantiate()
		button.associatedModSelection = mod
		button._modSelected.connect(handle_modSelection_selected)
		container.add_child(button)
		modList.append(button)

func switch_shop() -> void:
	selectedMod.queue_free()
	selectedMod = null
	
	if sandbox:
		sandbox_selections()
	else:
		if parentObject.curShop > parentObject.shopOrder.size() - 1:
			_on_button_4_pressed() #temp function
		else:
			if parentObject.shopOrder[parentObject.curShop] == 1:
				parentObject.roll_upgrades()
				add_selections(parentObject.upgradeSelection)
			else:
				parentObject.roll_mods()
				add_selections(parentObject.terminalSelection)

func reroll_selection() -> void:
	selectedMod = null
	parentObject.curReroll -= 1
	
	for obj in modList:
		if selectedMod != obj:
			obj.queue_free()
	modList.clear()
	
	match parentObject.shopOrder[parentObject.curShop]:
		0:
			parentObject.roll_mods()
			add_selections(parentObject.terminalSelection)
		1:
			parentObject.roll_upgrades()
			add_selections(parentObject.upgradeSelection)
