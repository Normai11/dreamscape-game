extends Node

@onready var terminal = preload("res://menus/in-game/terminal_menu.tscn")

const searchPath = "res://terminalSelections/modifiers/"
const searchPathUpgrade = "res://terminalSelections/upgrades/"

var modFiles : Array[TerminalSelection] = []
var upgradeFiles : Array[TerminalSelection]
# Format is {dataName : Index}
var modIndexes : Dictionary[String, int] = {}
# Format is {Name : [Instance, Count, MaxStack]}
var instantiatedModScenes : Dictionary[String, Array]
var gameMods : Array[String] = []
var scenePlayer : Player
var sceneCanvas : CanvasLayer
var sceneScreenies : SubViewport
var isSaferoom : bool = false
var RNG : RandomNumberGenerator = RandomNumberGenerator.new()

func update_sceneVitals() -> void:
	for node in get_tree().current_scene.get_children():
		if node is Player:
			scenePlayer = node
		elif node is CanvasLayer:
			sceneCanvas = node
			for child in node.find_children("*", "", true):
				if child is SubViewport:
					sceneScreenies = child

func get_modifier_selections() -> Array[TerminalSelection]:
	var search := DirAccess.open(searchPath)
	var files := search.get_files()
	var returningArray : Array[TerminalSelection]
	for file in files:
		var loadCheck = load(searchPath + "/" + file)
		if loadCheck is TerminalSelection:
			modIndexes[loadCheck.dataName] = returningArray.size()
			returningArray.append(loadCheck)
		else:
			loadCheck.free()
	return returningArray

func get_upgrade_selections() -> Array[TerminalSelection]:
	var search := DirAccess.open(searchPathUpgrade)
	var files := search.get_files()
	var returningArray : Array[TerminalSelection]
	for file in files:
		var loadCheck = load(searchPathUpgrade + "/" + file)
		if loadCheck is TerminalSelection:
			modIndexes[loadCheck.dataName] = returningArray.size()
			returningArray.append(loadCheck)
		else:
			loadCheck.free()
	return returningArray

func _ready() -> void:
	update_sceneVitals()
	add_commands()
	modFiles = get_modifier_selections()
	upgradeFiles = get_upgrade_selections()
	#Console.consoleSceneReload.connect(refresh_mods)

func add_commands() -> void:
	Console.add_command("set_fps", set_fps, ["int"], 1)
	Console.add_command("add_mod", add_mod_console, ["String", "int"], 2)
	Console.add_command("get_seed", get_seed, [], 0)
	Console.add_command("refresh_mods", refresh_mods, [], 0)
	Console.add_command("terminal", test_terminal)

func saferoom_trigger(enter : bool) -> void:
	isSaferoom = enter
	#refresh_mods()
	for enemy in instantiatedModScenes:
		var scene = instantiatedModScenes[enemy][0]
		if scene is ModifierEnemy:
			scene._saferoom(enter)

func set_fps(cap : String) -> void:
	Engine.max_fps = int(cap)
	Console.print_info("Framerate limit set to %s" % [cap])

func add_mod_console(mod : String, amt : String = "1") -> void:
	if !amt.is_valid_int():
		Console.print_error("Stack parameter is not an integer!")
	
	for i in int(amt):
		add_mod(mod)
		await get_tree().process_frame
	if !isSaferoom:
		for enemy in instantiatedModScenes:
			var data : Array = instantiatedModScenes[enemy]
			data[0]._mod_reset()

func refresh_mods() -> void:
	var staticArray = gameMods.duplicate()
	gameMods.clear()
	
	if !instantiatedModScenes.is_empty():
		for mod in instantiatedModScenes:
			if is_instance_valid(instantiatedModScenes[mod][0]):
				instantiatedModScenes[mod][0]._mod_cleanup()
		instantiatedModScenes.clear()
	for mod in staticArray:
		add_mod(mod)
		#await get_tree().process_frame

func add_mod(modName : String) -> void:
	update_sceneVitals()
	var fixedName : String = modName.to_lower()
	gameMods.append(modName)
	
	
	
	match fixedName:
		"stoplyte", "lyte":
			if !instantiatedModScenes.has("lyte"):
				add_to_scene(modFiles[modIndexes["lyte"]])
			else:
				var data : Array = instantiatedModScenes["lyte"]
				if data[1] >= data[2]:
					Console.print_error("Max stack reached!")
				else:
					data[1] += 1
					data[0].curStack = data[1]
		"disco":
			if !instantiatedModScenes.has("disco"):
				add_to_scene(modFiles[modIndexes["disco"]])
			else:
				var data : Array = instantiatedModScenes["disco"]
				if data[1] >= data[2]:
					Console.print_error("Max stack reached!")
				else:
					data[1] += 1
					data[0].curStack = data[1]
		"hex":
			if !instantiatedModScenes.has("hex"):
				add_to_scene(modFiles[modIndexes["hex"]])
			else:
				var data : Array = instantiatedModScenes["hex"]
				if data[1] >= data[2]:
					Console.print_error("Max stack reached!")
				else:
					data[1] += 1
					data[0].curStack = data[1]

func add_to_scene(instance : ModifierSelection) -> void:
			var scene : ModifierEnemy = instance.instanceScene.instantiate()
			var path : int = instance.instantiatePath
			var dictKey : String = instance.dataName
			var maxStack : int = instance.maxStack
			
			scene.playerReference = scenePlayer
			scene.dataName = dictKey
			if path == 1:
				sceneCanvas.add_child.call_deferred(scene)
			elif path == 2:
				sceneScreenies.add_child.call_deferred(scene)
			else:
				get_tree().current_scene.add_child.call_deferred(scene)
			
			instantiatedModScenes[dictKey] = [scene, 1, maxStack]

func get_seed() -> void:
	Console.print_info("Seed is %d" % [RNG.seed])

func test_terminal() -> void:
	update_sceneVitals()
	var instance = terminal.instantiate()
	
	sceneCanvas.add_child.call_deferred(instance)
