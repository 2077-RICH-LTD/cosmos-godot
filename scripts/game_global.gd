extends Node

var warship : Warship
var planet : Planet
var round : Round

var round_num : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	round_num = 0;
	warship = Warship.new()
	planet = Planet.new()
	round = Round.new()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
