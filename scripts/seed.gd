extends Area2D

var auto_collect_time = 3.0
var is_collecting = false
var fly_speed = 1000.0

# Target pozicija (desni donji ugao gde je UI)
var target_position = Vector2(900, 900)

func _ready():
	add_to_group("seeds")
	
	var timer = Timer.new()
	timer.wait_time = auto_collect_time
	timer.one_shot = true
	timer.timeout.connect(start_collect)
	add_child(timer)
	timer.start()

func start_collect():
	is_collecting = true
	print("Seed se sakuplja!")

func _process(delta):
	if is_collecting:
		# Leti ka UI counteru
		position = position.move_toward(target_position, fly_speed * delta)
		
		# Kada stigne, sakupi ga
		if position.distance_to(target_position) < 10:
			collect_seed()

func collect_seed():
	var main = get_tree().root.get_node("Main")
	if main.has_method("add_seed"):
		main.add_seed()
	
	queue_free() 
