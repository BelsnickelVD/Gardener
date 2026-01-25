extends CanvasLayer

@onready var left_bar: TextureRect = $LeftBar
@onready var right_bar: TextureRect = $RightBar

func _ready():
	update_bars()
	get_viewport().size_changed.connect(update_bars)

func update_bars():
	var viewport_size = get_viewport().get_visible_rect().size
	var base_size = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height")
	)

	var scale = min(
		viewport_size.x / base_size.x,
		viewport_size.y / base_size.y
	)

	var game_size = base_size * scale
	var bar_width = max((viewport_size.x - game_size.x) / 2.0, 0)

	# Left bar
	left_bar.position = Vector2.ZERO
	left_bar.size = Vector2(bar_width, viewport_size.y)

	# Right bar
	right_bar.position = Vector2(viewport_size.x - bar_width, 0)
	right_bar.size = Vector2(bar_width, viewport_size.y)
