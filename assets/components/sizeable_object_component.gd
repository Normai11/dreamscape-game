extends Component

@export_node_path("CollisionShape2D", "Control") var obj : NodePath
@export var targetSize : Vector2

func oneshot_action() -> void:
	await get_tree().process_frame
	
	var getObj = get_node_or_null(obj)
	if getObj is CollisionShape2D:
		getObj.shape.size = targetSize
	elif getObj is Control:
		getObj.size = targetSize
	oneshotComplete.emit()
