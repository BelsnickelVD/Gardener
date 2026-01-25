extends Node2D

@export var max_water: float = 100.0        # maksimalna količina vode
@export var regen_rate: float = 20.0        # koliko vode se dobija po sekundi

var current_water: float = max_water

@onready var water_label: Label = $WaterLabel    # trenutna količina vode
@onready var stats_label: Label = $StatsLabel   # novi label za dmg i regen

func _process(delta):
	# regeneriši vodu
	current_water += regen_rate * delta
	current_water = min(current_water, max_water)
	
	# update UI
	if water_label:
		water_label.text = "Water: " + str(int(current_water)) + " / " + str(int(max_water))
	
	# update stats
	var main = get_tree().root.get_node("Main")
	if stats_label and main:
		stats_label.text = "Regen: %.1f/s" % [
			regen_rate,
		]
