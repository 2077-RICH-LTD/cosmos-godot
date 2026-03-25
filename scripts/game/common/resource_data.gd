# ResourceData.gd
extends RefCounted
class_name ResourceData

var type: int = ResourceType.Type.NONE
var amount: float = 0.0
var i: int = 0
var j: int = 0

func _init(_type: int = ResourceType.Type.NONE, _amount: float = 0.0, _i: int = 0, _j: int = 0) -> void:
	type = _type
	amount = _amount
	i = _i
	j = _j

func clone() -> ResourceData:
	var r = ResourceData.new()
	r.type = type
	r.amount = amount
	r.i = i
	r.j = j
	return r
