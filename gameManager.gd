extends Node
signal saferoom
signal updated_vitals

@onready var terminal = preload("res://menus/in-game/terminal_menu.tscn")

@export var gameParent : Node
@export var roomManager : RoomManager
@export var rerollBonus : int = 0
@export var levelTimer : float = 120.0
var curTimer : float = 120.0

const searchPath = "res://terminalSelections/modifiers/"
const searchPathUpgrade = "res://terminalSelections/upgrades/"

var modFiles : Dictionary[String, TerminalSelection] = {}
var upgradeFiles : Dictionary[String, UpgradeSelection] = {}
# {DataName, [Count, maxStack, Scene (if exists), TerminalSelection]}
var modTrack : Dictionary[String, Array]
var upgrdTrack : Dictionary[String, Array]
var gameMods : Array[String] = []
var gameUpgrades : Array[String] = []
var scenePlayer : Player
var sceneCanvas : CanvasLayer
var sceneScreenies : SubViewport
var isSaferoom : bool = true
var RNG : RandomNumberGenerator = RandomNumberGenerator.new()

func update_sceneVitals() -> void:
	if !gameParent:
		gameParent = get_tree().current_scene
	
	for node in gameParent.get_children():
		if node is Player:
			scenePlayer = node
		elif node is CanvasLayer:
			sceneCanvas = node
			for child in node.find_children("*", "", true):
				if child is SubViewport:
					sceneScreenies = child
	
	updated_vitals.emit()

func get_modifier_selections() -> Dictionary[String, TerminalSelection]:
	var search := DirAccess.open(searchPath)
	var files := search.get_files()
	var returningArray : Dictionary[String, TerminalSelection]
	for file in files:
		var loadCheck = load(searchPath + "/" + file)
		if loadCheck is TerminalSelection:
			returningArray[loadCheck.dataName] = loadCheck
		else:
			loadCheck.free()
	return returningArray

func get_upgrade_selections() -> Dictionary[String, UpgradeSelection]:
	var search := DirAccess.open(searchPathUpgrade)
	var files := search.get_files()
	var returningArray : Dictionary[String, UpgradeSelection]
	for file in files:
		var loadCheck = load(searchPathUpgrade + "/" + file)
		if loadCheck is UpgradeSelection:
			returningArray[loadCheck.dataName] = loadCheck
		else:
			loadCheck.free()
	return returningArray

func _ready() -> void:
	update_sceneVitals()
	add_commands()
	saferoom_trigger(isSaferoom)
	modFiles = get_modifier_selections()
	upgradeFiles = get_upgrade_selections()
	
	for mod in DataStore.runData["mods"]:
		add_mod(modFiles[mod])

func _physics_process(delta: float) -> void:
	if !isSaferoom:
		curTimer -= delta
		if curTimer <= 0 && roomManager:
			if !roomManager.punishmentActive:
				roomManager.begin_punishment()

func add_commands() -> void:
	Console.add_command("set_fps", set_fps, ["int"], 1)
	Console.add_command("get_seed", get_seed, [], 0)
	Console.add_command("inst_mods", instantiate_mods, [], 0)
	Console.add_command("terminal", test_terminal)
	Console.add_command("add_mod", mod_console, ["String"], 1)
	Console.add_command("add_upgrd", upgrd_console, ["String"], 1)
	Console.add_command("set_time", set_timer, ["float"], 1)
	Console.add_command("set_zone", change_zone, ["int"], 1)

func saferoom_trigger(enter : bool) -> void:
	isSaferoom = enter
	saferoom.emit(enter)
	if !enter:
		curTimer = levelTimer
		instantiate_mods()
	else:
		for mod in modTrack:
			var getScene = modTrack[mod][2]
			if getScene is ModifierEnemy:
				getScene._mod_cleanup()

func set_fps(cap : String) -> void:
	Engine.max_fps = int(cap)
	Console.print_info("Framerate limit set to %s" % [cap])

func mod_console(modName : String) -> void:
	if modFiles.has(modName):
		add_mod(modFiles[modName])
	else:
		Console.print_error("Mod does not exist!")

func upgrd_console(upgrdName : String) -> void:
		if upgradeFiles.has(upgrdName):
			add_mod(upgradeFiles[upgrdName])
		else:
			Console.print_error("Upgrade does not exist!")

func add_mod(mod : TerminalSelection) -> void:
	#update_sceneVitals()
	
	if mod is UpgradeSelection:
		gameUpgrades.append(mod.dataName)
		
		if upgrdTrack.has(mod.dataName):
			upgrdTrack[mod.dataName][0] += 1
		else:
			upgrdTrack[mod.dataName] = [1, mod.maxStack, null, mod]
		
		DataStore.runData["mods"] = gameMods
	else:
		gameMods.append(mod.dataName)
		
		if modTrack.has(mod.dataName):
			modTrack[mod.dataName][0] += 1
		else:
			modTrack[mod.dataName] = [1, mod.maxStack, null, mod]
		
		DataStore.runData["mods"] = gameMods

func instantiate_mods() -> void:
	for mod in modTrack.values():
		if mod[3] is ModifierSelection:
			add_to_scene(mod[3])

func add_to_scene(instance : ModifierSelection) -> void:
			var scene : ModifierEnemy = instance.instanceScene.instantiate()
			var path : int = instance.instantiatePath
			var dictKey : String = instance.dataName
			
			scene.playerReference = scenePlayer
			scene.curStack = modTrack[dictKey][0]
			scene.dataName = dictKey
			if path == 1:
				sceneCanvas.add_child.call_deferred(scene)
			elif path == 2:
				sceneScreenies.add_child.call_deferred(scene)
			else:
				get_tree().current_scene.add_child.call_deferred(scene)
			
			modTrack[instance.dataName][2] = scene

func get_seed() -> void:
	Console.print_info("Seed is %d" % [RNG.seed])

func test_terminal() -> void:
	update_sceneVitals()
	var instance = terminal.instantiate()
	
	sceneCanvas.add_child.call_deferred(instance)

func set_timer(time : String) -> void:
	var realTime = float(time)
	curTimer = realTime

func change_zone(zone : String) -> void:
	var realZone = int(zone)
	DataStore.runData["zone"] = realZone
	updated_vitals.emit()
