extends Area2D

signal bug_removed

@export var move_direction: Vector2 = Vector2.DOWN
@export var speed: float = 100.0
@export var hp: int = 2

# audio nodes (otpornije)
@onready var bug_hit: AudioStreamPlayer = $bug_hit if has_node("bug_hit") else null

var seed_scene: PackedScene = preload("res://scenes/seed.tscn")

func _ready():
	add_to_group("bugs")
	if has_node("Area2D"):
		$Area2D.area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	position += move_direction.normalized() * speed * delta
	if position.y > 2000:
		escape()

# ================= COLLISION =================
func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("bugs"):
		return  # ne diramo druge bube
	if area.name.begins_with("WaterDrop") and has_method("take_damage"):
		take_damage()

# ================= DAMAGE =================
func take_damage() -> void:
	AudioManager.play_bug_hit()

	hp -= 1
	if hp <= 0:
		die()

# ================= DEATH =================
func die() -> void:
	AudioManager.play_bug_death()
	if randf() <= 0.4:
		var seed = seed_scene.instantiate()
		seed.position = position
		get_parent().add_child(seed)

	emit_signal("bug_removed")
	queue_free()

# ================= ESCAPE =================
func escape() -> void:
	emit_signal("bug_removed")
	queue_free()
