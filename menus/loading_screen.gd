extends Control

@onready var text : Label = $statusText
@onready var progress : ProgressBar = $statusBar

var canLoad : bool = false
var loadProgress : Array = []
var sceneStatus : int = 0
var scenePath : String

func set_load(path : String) -> void:
	scenePath = path
	ResourceLoader.load_threaded_request(scenePath)
	canLoad = true

func _ready() -> void:
	get_tree().paused = false
	if canLoad:
		progress.indeterminate = false

func _process(_delta: float) -> void:
	if canLoad:
		sceneStatus = ResourceLoader.load_threaded_get_status(scenePath, loadProgress)
		progress.value = loadProgress[0]
		if sceneStatus == ResourceLoader.THREAD_LOAD_LOADED:
			canLoad = false
			load_scene()

func load_scene() -> void:
	if scenePath:
		var scene : PackedScene = ResourceLoader.load_threaded_get(scenePath)
		var newScene = scene.instantiate()
		var oldScene = get_tree().current_scene
		
		GameManager.gameParent = newScene
		GameManager.update_sceneVitals()
		#await GameManager.updated_vitals
		
		get_tree().root.add_child(newScene)
		get_tree().current_scene = newScene
		oldScene.queue_free()
		
		queue_free()
