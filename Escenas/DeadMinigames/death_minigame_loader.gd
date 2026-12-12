extends Node

@onready var scene_handler: Node = get_tree().get_first_node_in_group("scene_handler")

@export var minigames: Array[PackedScene]
var minigame_scene: Node

@onready var animatronic := Global.killed_by

func _ready() -> void:
	animatronic = "chica"
	print("Current anim: ", animatronic)
	print("Enter -> complete | Space -> Save | Esc to exit")
	load_minigame()

func load_minigame():
	match animatronic:
		"bonnie":
			minigame_scene = minigames[0].instantiate()
			add_child(minigame_scene)
		"chica":
			minigame_scene = minigames[1].instantiate()
			add_child(minigame_scene)
		_:
			autocomplete = true

@export var chica_easter_egg: PackedScene
func load_chica_easter_egg():
	autocomplete = false #por si acaso
	minigame_scene = chica_easter_egg.instantiate()
	add_child(minigame_scene)


@export var autocomplete := false
func _input(event: InputEvent) -> void:
	if not autocomplete: return
	var decision: Global.Estado
	if event.is_action_pressed("Enter"):
		decision = Global.Estado.COMPLETADO
	elif event.is_action_pressed("Space"):
		decision = Global.Estado.SALVADO
	elif event.is_action_pressed("Esc"):
		decision = Global.Estado.STANDBY
	else:
		return
	Global.dm[animatronic] = decision
	exit(decision)
	print(event, " | ", decision)

func complete():
	exit(Global.Estado.COMPLETADO)

func escape():
	exit(Global.Estado.STANDBY)

func exit(decision: Global.Estado):
	
	if decision == Global.Estado.STANDBY:
		scene_handler.change_to_death_scene()
	
	else:
		if decision == Global.Estado.COMPLETADO:
			Global.just_death_min = "k" + animatronic
		if decision == Global.Estado.SALVADO:
			Global.just_death_min = "s" + animatronic
		scene_handler.change_to_shift()
