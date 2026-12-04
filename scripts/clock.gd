extends Node

var msec: int = 0
var seconds: float = 0.0

func _process(delta: float) -> void:
	seconds += delta
	msec = roundi(seconds * 1000.0)
