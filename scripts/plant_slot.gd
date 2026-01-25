extends Area2D
enum State { EMPTY, GROWING, READY }
var current_state = State.EMPTY
var grow_time := 5.0
var growth_timer := 0.0
var fruit_price := 10
var mouse_inside := false
@onready var startSoil = $StartSoil
@onready var plantedSoil = $PlantedSoil
@onready var fruit = $Fruit
@onready var collision = $CollisionShape2D

func _ready():
	input_pickable = true
	update_visuals()

func _input(event):
	# === HOVER DETECTION ===
	if event is InputEventMouseMotion:
		var inside := is_mouse_inside(event.position)
		if inside and not mouse_inside:
			mouse_inside = true
			on_mouse_enter()
		elif not inside and mouse_inside:
			mouse_inside = false
			on_mouse_exit()
	# === CLICK DETECTION ===
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if mouse_inside:
				on_click()

func is_mouse_inside(mouse_pos: Vector2) -> bool:
	if collision.shape == null:
		return false
	var local_mouse := to_local(mouse_pos)
	if collision.shape is RectangleShape2D:
		var extents = collision.shape.extents
		return Rect2(-extents, extents * 2).has_point(local_mouse)
	if collision.shape is CircleShape2D:
		return local_mouse.length() <= collision.shape.radius
	return false

func on_mouse_enter():
	if current_state == State.EMPTY or current_state == State.READY:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func on_mouse_exit():
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func on_click():
	var main = get_tree().root.get_node("Main")
	match current_state:
		State.EMPTY:
			if main.has_method("try_plant_seed") and main.try_plant_seed():
				plant_seed()
		State.READY:
			harvest()

func _process(delta):
	if current_state == State.GROWING:
		growth_timer += delta
		if growth_timer >= grow_time:
			current_state = State.READY
			update_visuals()

func plant_seed():
	current_state = State.GROWING
	growth_timer = 0.0
	update_visuals()

func harvest():
	var main = get_tree().root.get_node("Main")
	AudioManager.play_money()
	if main.has_method("add_money"):
		main.add_money(fruit_price, global_position)
	current_state = State.EMPTY
	growth_timer = 0.0
	update_visuals()

func update_visuals():
	match current_state:
		State.EMPTY:
			fruit.visible = false
			startSoil.visible = true
			plantedSoil.visible = false
		State.GROWING:
			fruit.visible = false
			startSoil.visible = false
			plantedSoil.visible = true
		State.READY:
			fruit.visible = true
			startSoil.visible = false
			plantedSoil.visible = true

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	pass

func _on_mouse_entered() -> void:
	pass
