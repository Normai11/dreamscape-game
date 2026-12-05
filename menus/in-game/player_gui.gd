extends Control

func _process(delta: float) -> void:
	$Label.text = str(roundi(abs(GameManager.curTimer)))
	if GameManager.curTimer < -0.49:
		$Label.modulate = Color.RED
	else:
		$Label.modulate = Color.WHITE
