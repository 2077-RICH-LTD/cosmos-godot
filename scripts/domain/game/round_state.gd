extends RefCounted
class_name RoundState

var index: int = 1
var phase: String = "prepare"

func advance_phase(next_phase: String) -> void:
	phase = next_phase

func advance_round() -> void:
	index += 1
	phase = "prepare"

