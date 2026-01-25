extends Area2D

func _ready():
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D):
	if area.is_in_group("bugs"):
		var main = get_tree().root.get_node("Main")
		main.lose_hp(1)

		if area.has_method("escape"):
			area.escape()
		else:
			area.queue_free()
