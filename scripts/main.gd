extends Node2D

# ---------------- RESOURCES ----------------
var seeds_collected := 0
var money := 0

# ---------------- HEALTH ----------------
@export var max_hp: int = 3
var current_hp: int

# ---------------- UI REFERENCES ----------------
@onready var seed_counter_label: Label = $UI/SeedCounter
@onready var gold_counter_label: Label = $UI/GoldCounter
@onready var hearts_container: HBoxContainer = $UI/Hearts
@onready var water_bar: ProgressBar = $Well/WaterLevelBar


# ---------------- SYSTEM REFERENCES ----------------
@onready var well = $Well  # DODAJ OVO - referenca na Well

func _ready():
	print("Igra počela!")
	current_hp = max_hp
	update_hearts()
	update_seed_ui()
	update_money_ui()
	
	# Postavi početne vrednosti water bara
	if water_bar and well:
		water_bar.max_value = well.max_water
		water_bar.value = well.current_water

func _process(delta):
	# DODAJ OVO - update water bar svaki frame
	update_water_ui()

# ================== WATER UI ==================
func update_water_ui():
	if water_bar and well:
		water_bar.value = well.current_water
		
# ================== HEALTH ==================

func lose_hp(amount: int = 1):
	current_hp -= amount
	current_hp = max(current_hp, 0)
	update_hearts()

	print("HP:", current_hp)

	if current_hp <= 0:
		game_over()

func update_hearts():
	for i in range(hearts_container.get_child_count()):
		var heart = hearts_container.get_child(i)
		heart.visible = i < current_hp

func game_over():
	show_game_over()

# ================== SEEDS ==================

func add_seed():
	seeds_collected += 1
	print("Sakupio seed! Ukupno:", seeds_collected)
	update_seed_ui()

func try_plant_seed() -> bool:
	if seeds_collected > 0:
		seeds_collected -= 1
		update_seed_ui()
		return true
	else:
		print("Nemaš seedova!")
		return false

func update_seed_ui():
	if seed_counter_label:
		seed_counter_label.text = "Seeds: " + str(seeds_collected)

# ================== MONEY ==================

func add_money(amount: int, popup_position: Vector2):
	money += amount
	update_money_ui()
	show_money_popup(amount, popup_position)

func update_money_ui():
	if gold_counter_label:
		gold_counter_label.text = "Money: " + str(money) +"$"

func show_money_popup(amount: int, popup_position: Vector2):
	var popup := Label.new()
	popup.text = "+$" + str(amount)
	popup.add_theme_color_override("font_color", Color(1, 0.9, 0))
	popup.modulate = Color(1, 1, 1, 1)
	popup.global_position = popup_position
	popup.z_index = 1000
	add_child(popup)

	popup.scale = Vector2(0.5, 0.5)

	var tween = create_tween()
	tween.tween_property(popup, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	tween.tween_property(popup, "global_position:y", popup.global_position.y - 50, 0.8)
	tween.tween_property(popup, "modulate:a", 0.0, 0.8)
	tween.tween_callback(popup.queue_free)

# ================== END SCREEN ==================

func show_game_over():
	print("GAME OVER!")
	var game_over_inst = load("res://scenes/Menu/gameOver.tscn").instantiate()
	get_tree().root.add_child(game_over_inst)

	game_over_inst.show_ui()
	get_tree().paused = true


	
