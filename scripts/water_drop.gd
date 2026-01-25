extends Area2D

var speed = 600

func _ready():
	area_entered.connect(_on_area_entered)

func _process(delta):
	position.y -= speed * delta
	if position.y < -50:
		queue_free()

func _on_area_entered(area):
	if area.is_in_group("bugs") and area.has_method("take_damage"):
		area.take_damage()
		queue_free()
