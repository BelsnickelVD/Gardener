extends Node2D

# ----- BRZINA KRETANJA -----
@export var move_speed: float = 300.0

# ----- SCENA ZA KAP VODE -----
var water_drop_scene: PackedScene = preload("res://scenes/waterDrop.tscn")

# ----- X POZICIJE 5 KOLONA -----
var columns = [340, 440, 540, 640, 740]
var current_column = 2  # počinje u sredini

# ----- WATER SYSTEM -----
@export var water_cost_per_shot: float = 10.0
@onready var well = get_parent().get_node("Well")  # promeni putanju ako je drugačija

func _ready():
	# Postavi početnu poziciju
	position.x = columns[current_column]
	position.y = 750

func _process(delta):
	# Kretanje levo/desno
	if Input.is_action_pressed("ui_left"):
		position.x -= move_speed * delta
		position.x = max(position.x, 280)
	if Input.is_action_pressed("ui_right"):
		position.x += move_speed * delta
		position.x = min(position.x, 800)

	# Pucanje vodom kada se pritisne Space / Enter
	if Input.is_action_just_pressed("ui_accept"):
		shoot_water()

# ----- FUNKCIJA ZA PUCANJE -----
func shoot_water():
	if well.current_water >= water_cost_per_shot:
		# Troši vodu
		well.current_water -= water_cost_per_shot

		# Instanciraj kap vode
		var water = water_drop_scene.instantiate()
		AudioManager.play_shoot()
		water.position = position + Vector2(0, -60)
		get_parent().add_child(water)

		print("Pucao sam vodu! Preostalo vode:", int(well.current_water))
	else:
		print("Nema dovoljno vode za pucanje!")
