extends Node2D

# Brzina kretanja između kolona
@export var move_speed = 10.0

# X pozicije 5 kolona
var columns = [290, 390, 490, 590, 690]  # Prilagođeno za našu play area

# Trenutna kolona (0-4), počinje na sredini
var current_column = 2

func _ready():
	print("Hose je spawnovao!")
	print("Pozicija: ", position)
	print("Kolone: ", columns)
	print("Trenutna kolona: ", current_column)
	
	# Postavi početnu poziciju
	position.x = columns[current_column]
	position.y = 1700
	
	print("Nova pozicija: ", position)

func _process(delta):
	# Detektuj input za levo
	if Input.is_action_just_pressed("ui_left") and current_column > 0:
		current_column -= 1
	
	# Detektuj input za desno
	if Input.is_action_just_pressed("ui_right") and current_column < 4:
		current_column += 1
	
	# Glatko pomeranje ka ciljanoj koloni
	position.x = lerp(position.x, float(columns[current_column]), move_speed * delta)
