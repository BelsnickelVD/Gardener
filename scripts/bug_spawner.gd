extends Node2D
# ================= SCENES =================
var normal_bug: PackedScene = preload("res://scenes/Enemies/bug.tscn")
var fast_bug: PackedScene = preload("res://scenes/Enemies/bug_fast.tscn")
var slow_bug: PackedScene = preload("res://scenes/Enemies/bug_slow.tscn")
var boss_bug: PackedScene = preload("res://scenes/Enemies/bug_boss.tscn")
# ================= SPAWN DATA =================
var columns = [340, 440, 540, 640, 740]
@export var spawn_interval: float = 1.2
@export var total_waves: int = 5
@export var wave_pause_time: float = 5.0
# ================= STATE =================
var current_wave: int = 0
var bugs_alive: int = 0
var spawn_pool: Array[PackedScene] = []
var spawn_timer: Timer
var wave_timer: Timer
var countdown_time: float = 0
var showing_countdown: bool = false
@onready var wave_label: Label = get_tree().root.get_node("Main/UI/WaveLabel")
@onready var countdown_label: Label = get_tree().root.get_node("Main/UI/CountdownLabel")
# ================= READY =================
func _ready():
	spawn_timer = Timer.new()
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(spawn_bug)
	add_child(spawn_timer)
	wave_timer = Timer.new()
	wave_timer.one_shot = true
	wave_timer.timeout.connect(start_next_wave)
	add_child(wave_timer)
	
	# Hide countdown at start
	if countdown_label:
		countdown_label.visible = false
	
	start_next_wave()

# ================= PROCESS =================
func _process(delta):
	if showing_countdown:
		var previous_second = ceil(countdown_time + delta)
		countdown_time -= delta
		var current_second = ceil(countdown_time)
		
		if countdown_label:
			countdown_label.text = "Next wave in %d" % current_second
		
		# Play sound when second changes
		if current_second != previous_second and current_second > 0:
			AudioManager.play_countdown_sfx()
		
		if countdown_time <= 0:
			showing_countdown = false
			if countdown_label:
				countdown_label.visible = false

# ================= WAVE LOGIC =================
func start_next_wave():
	current_wave += 1
	if current_wave > total_waves:
		if wave_label:
			wave_label.text = "ALL WAVES CLEARED!"
		print("SVE RUNDE ZAVRŠENE 🎉")
		return
	bugs_alive = 0
	spawn_pool.clear()
	# ---------- WAVE SETUP ----------
	if current_wave == 1:
		add_to_pool(normal_bug, 9)
		add_to_pool(fast_bug, 1)
	elif current_wave == 2:
		add_to_pool(normal_bug, 11)
		add_to_pool(fast_bug, 3)
		add_to_pool(slow_bug, 1)
	elif current_wave == 3:
		add_to_pool(normal_bug, 10)
		add_to_pool(fast_bug, 5)
		add_to_pool(slow_bug, 5)
	elif current_wave == 4:
		add_to_pool(normal_bug, 10)
		add_to_pool(fast_bug, 8)
		add_to_pool(slow_bug, 7)
	elif current_wave == 5:
		add_to_pool(normal_bug, 10)
		add_to_pool(fast_bug, 6)
		add_to_pool(slow_bug, 4)
	# 🔀 IZMEŠAJ REDOSLED (OBIČNE BUBE)
	spawn_pool.shuffle()
	# 👑 BOSS IDE POSLEDNJI U WAVE 5
	if current_wave == 5:
		spawn_pool.append(boss_bug)
	update_wave_ui()
	print("Wave", current_wave, "počela")
	spawn_timer.start()
# ================= SPAWNING =================
func spawn_bug():
	if spawn_pool.is_empty():
		spawn_timer.stop()
		return
	var bug_scene = spawn_pool.pop_front()
	var bug = bug_scene.instantiate()
	# 👑 Boss ide u centar, ostali random kolona
	if bug_scene == boss_bug:
		var viewport_width = get_viewport_rect().size.x
		bug.position = Vector2(viewport_width / 2, -80)
	else:
		var random_column = columns[randi() % columns.size()]
		bug.position = Vector2(random_column, -50)
	bug.bug_removed.connect(_on_bug_removed)
	get_parent().add_child(bug)
	bugs_alive += 1
# ================= BUG REMOVED =================
func _on_bug_removed():
	bugs_alive -= 1
	if bugs_alive <= 0 and spawn_pool.is_empty():
		print("Wave", current_wave, "završena")
		start_wave_pause()
# ================= POOL HELPER =================
func add_to_pool(scene: PackedScene, count: int):
	for i in count:
		spawn_pool.append(scene)
# ================= PAUSE =================
func start_wave_pause():
	# Start countdown display
	countdown_time = wave_pause_time
	showing_countdown = true
	if countdown_label:
		countdown_label.visible = true
		countdown_label.text = str(int(countdown_time))
	
	wave_timer.start(wave_pause_time)
# ================= UI =================
func update_wave_ui():
	if wave_label:
		wave_label.text = "Wave %d / %d" % [current_wave, total_waves]
