extends Node

@export var secondary_process: GDScript

func _ready() -> void:
	hide()

func launch_main() -> int:
	var pid := OS.create_process(
		OS.get_executable_path(),
		[]
	)
	return pid

func launch_secondary_process() -> int:
	var path := "res://Escenas/DeadMinigames/Chica/chica_minigame.tscn"
	var pid := OS.create_process(
		path,
		[]
	)
	return pid

func hide():
	pass
