extends Control

@export var game_scene: PackedScene
var fade_scene = preload("res://scenes/fadeTransition.tscn")
var fade_instance = null
var game_scene_path = "res://main.tscn"

func _ready():
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _on_btn_play_pressed() -> void:
	get_tree().change_scene_to_packed(game_scene)
	
	fade_instance = fade_scene.instantiate()
	add_child(fade_instance)
	
	# Pokreni fade_out animaciju
	var anim_player = fade_instance.get_node("AnimationPlayer")
	anim_player.play("fade_to_black")
	
	# Kada se animacija završi, promeni scenu
	anim_player.animation_finished.connect(_on_fade_finished)

func _on_btn_quit_pressed() -> void:
	get_tree().quit()
	
func _on_fade_finished(anim_name):
	if anim_name == "fade_from_black":
	# Promeni scenu
		get_tree().change_scene_to_file(game_scene_path)
