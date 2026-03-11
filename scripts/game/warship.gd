extends Resource
class_name Warship

var hero_onbaord : Array[HeroDef]
var hero_garveyard : Array[int]

var health : int
var atk : int

func _init() -> void:
	health = 100;
