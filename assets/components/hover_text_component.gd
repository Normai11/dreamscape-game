extends Component
signal send_data

@export var headerLine : int = 0
@export var descLine : int = 0

func _ready() -> void:
	super()

func emit_data() -> void:
	var data : Array[int] = [headerLine, descLine]
	send_data.emit(data)
