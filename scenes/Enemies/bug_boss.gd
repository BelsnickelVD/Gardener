extends Area2D

signal bug_removed

@export var move_direction: Vector2 = Vector2.DOWN
@export var speed: float = 40.0
@export var max_hp: int = 20      # 👑 boss max HP
@export var damage: int = 3       # 💥 boss damage

var hp: int
var is_dead: bool = false

@onready var bug_death: AudioStreamPlayer = $bug_death if has_node("bug_death") else null
@onready var bug_hit: AudioStreamPlayer = $bug_hit if has_node("bug_hit") else null
@onready var health_bar: ProgressBar = $CanvasLayer/BossHealthBar if has_node("CanvasLayer/BossHealthBar") else null

var seed_scene: PackedScene = preload("res://scenes/seed.tscn")

func _ready():
	add_to_group("bugs")
	hp = max_hp
	AudioManager.play_boss_spawn()
	# spawn u centru ekrana
	var viewport_width = get_viewport_rect().size.x
	position.x = viewport_width / 2

	# health bar setup
	if health_bar:
		health_bar.max_value = max_hp
		health_bar.value = hp
		health_bar.visible = true

	if has_node("Area2D"):
		$Area2D.area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	position += move_direction.normalized() * speed * delta
	if position.y > 2000:
		escape()

# ================= COLLISION =================
func _on_area_entered(area: Area2D) -> void:
	if area.name.begins_with("WaterDrop") and has_method("take_damage"):
		take_damage()

# ================= DAMAGE =================
func take_damage() -> void:
	if is_dead:
		return  # ignore any damage after death

	AudioManager.play_bug_hit()
	hp -= 1
	if health_bar:
		health_bar.value = hp

	if hp <= 0:
		is_dead = true  # mark dead immediately
		die()            # play death stuff
		await get_tree().create_timer(1.0).timeout
		show_victory()
		queue_free()     # free after victory screen delay


# ================= DEATH =================
func die() -> void:
	AudioManager.play_boss_death()

	if randf() <= 0.6:
		var seed = seed_scene.instantiate()
		seed.position = position
		get_parent().add_child(seed)

	if health_bar:
		health_bar.visible = false

	emit_signal("bug_removed")

	# stop any AI / movement / animation here
	set_physics_process(false)
	set_process(false)
	
# ================= VICTORY SCREEN =================
func show_victory():
	# Load menu overlay
	
	var menu = load("res://scenes/Menu/victoryScreen.tscn").instantiate()
	
	# Optional: move to CanvasLayer if not already
	# menu = menu as CanvasLayer

	# Add to the current scene (on top)
	get_tree().current_scene.add_child(menu)
	
	# Pause the game behind
	get_tree().set_pause(true)

# ================= ESCAPE =================
func escape() -> void:
	var main = get_tree().root.get_node("Main")
	if main and main.has_method("lose_hp"):
		main.lose_hp(damage)

	if health_bar:
		health_bar.visible = false

	emit_signal("bug_removed")
	queue_free()
