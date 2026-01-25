extends CanvasLayer

@export var main_menu_scene: PackedScene  # scena glavnog menija
@export var game_scene: PackedScene       # scena igre za restart

func _ready():
	# Sakrij UI dok ne pozovemo Game Over
	hide_ui()
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	hide_ui()
	get_tree().change_scene_to_packed(game_scene)

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	hide_ui()
	get_tree().change_scene_to_packed(main_menu_scene)


func show_ui():
	visible = true

func hide_ui():
	visible = false
