extends Node2D

# ================= PRICES =================
@export var water_price := 10
@export var heart_price := 20
@export var water_cap_price := 30
@export var water_regen_price := 35

# ================= VALUES =================
@export var water_amount := 25.0
@export var water_cap_increase := 20.0
@export var water_regen_increase := 10.0

# ================= UI =================
@onready var btn_water: Button = $BuyWater
@onready var btn_heart: Button = $BuyHeart
@onready var btn_cap: Button = $UpgradeWaterCap
@onready var btn_regen: Button = $UpgradeWaterRegen

# ================= READY =================
func _ready():
	update_texts()

	btn_water.pressed.connect(buy_water)
	btn_heart.pressed.connect(buy_heart)
	btn_cap.pressed.connect(upgrade_water_cap)
	btn_regen.pressed.connect(upgrade_water_regen)
	
	# ONEMOGUĆI SPACE/ENTER TRIGGER
	disable_ui_accept(btn_water)
	disable_ui_accept(btn_heart)
	disable_ui_accept(btn_cap)
	disable_ui_accept(btn_regen)

# Nova helper funkcija
func disable_ui_accept(button: Button):
	# Ukloni ui_accept iz button shortcut-a
	button.focus_mode = Control.FOCUS_NONE  # Dugme ne može dobiti focus

# ================= HELPERS =================
func main():
	return get_tree().root.get_node("Main")

func well():
	return main().get_node("Well")

func can_afford(price: int) -> bool:
	return main().money >= price

func spend_money(price: int):
	main().money -= price
	main().update_money_ui()

func update_texts():
	btn_water.text = "Buy Water ($%d)" % water_price
	btn_heart.text = "Buy Heart ($%d)" % heart_price
	btn_cap.text = "Water Cap ($%d)" % water_cap_price
	btn_regen.text = "Water Regen ($%d)" % water_regen_price

# ================= BUY WATER =================
func buy_water():
	if not can_afford(water_price):
		return

	spend_money(water_price)

	well().current_water = min(
		well().current_water + water_amount,
		well().max_water
	)

# ================= BUY HEART =================
func buy_heart():
	if main().current_hp >= main().max_hp:
		return

	if not can_afford(heart_price):
		return

	spend_money(heart_price)

	main().current_hp += 1
	main().update_hearts()

	heart_price += 10
	update_texts()

# ================= WATER CAP =================
func upgrade_water_cap():
	if not can_afford(water_cap_price):
		return

	spend_money(water_cap_price)

	well().max_water += water_cap_increase

	water_cap_price += 20
	update_texts()

# ================= WATER REGEN =================
func upgrade_water_regen():
	if not can_afford(water_regen_price):
		return

	spend_money(water_regen_price)

	well().regen_rate += water_regen_increase

	water_regen_price += 25
	update_texts()
