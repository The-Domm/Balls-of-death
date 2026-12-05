extends CanvasLayer
@onready var list_container: VBoxContainer = $Control/ScrollContainer/VBoxContainer
@onready var parent = get_parent()
var upgrades := {
	&"more_balls": UpgradeData.new("More Balls",3,1,func(initial_cost:int, level:int): return initial_cost*level+1),
	&"faster_balls": UpgradeData.new("Faster Balls",3,1,func(initial_cost:int, level:int): return initial_cost*level+1,func(level:int): return 3000*pow(1.2,level)),
	&"bouncier_balls": UpgradeData.new("Bouncier Balls",3,1,func(initial_cost:int, level:int): return initial_cost*level+1),
	&"more_rewind": UpgradeData.new("More Rewind",3,1,func(initial_cost:int, level:int): return initial_cost*level+1,func(level:int): return 60*pow(1.4,level)),
}
const UPGRADE_BUTTON=preload("res://scenes/upgrade_button.tscn")
var buttons := {}
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()
	for ID in upgrades:
		var button =UPGRADE_BUTTON.instantiate()
		list_container.add_child(button)
		button.upgrade_clicked.connect(_on_upgrade_clicked)
		buttons[ID]=button
	refresh_button()

func _process(delta: float) -> void:
	pass

func show_screen() -> void:
	show()
	refresh_button()
	Engine.time_scale = 0

func hide_screen()->void:
	hide()
	Engine.time_scale = 1
	


func _on_upgrade_clicked(id: String) -> void:
	var data = upgrades[id]
	print("click")
	if(data.get_cost()>GameManager.points || data.level>=data.max_level):
		return
	else: 
		data.level+=1
		GameManager.points -= data.get_cost()
		refresh_button()
		
func refresh_button() ->void:
	for ID in buttons:
		var data = upgrades[ID]
		var button = buttons[ID]
		button.update_display(
			ID,
			data.name,
			data.level,
			data.max_level,
			data.get_cost(),
			GameManager.points >= data.get_cost()
		)
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("upgrade_screen"):
		if visible:
			hide_screen()
		else:
			show_screen()
