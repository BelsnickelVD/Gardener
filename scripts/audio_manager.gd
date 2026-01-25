extends Node

@onready var bug_death = $BugDeathPlayer
@onready var shoot_sound = $Shoot  # ako imaš
@onready var bug_hit = $BugHit  # ako imaš
@onready var money = $Money  # ako imaš
@onready var boss_spawn = $BossSpawn  # ako imaš
@onready var boss_death = $BossDeath  # ako imaš
@onready var countdown_sfx = $Countdown  # ako imaš

func play_bug_death():
	if bug_death:
		bug_death.play()

func play_shoot():
	if shoot_sound:
		shoot_sound.play()

func play_bug_hit():
	if bug_hit:
		bug_hit.play()

func play_money():
	if money:
		money.play()

func play_boss_spawn():
	if boss_spawn:
		boss_spawn.play()

func play_boss_death():
	if boss_death:
		boss_death.play()

func play_countdown_sfx():
	if countdown_sfx:
		countdown_sfx.play()
