extends Node

@export var secondary_process: GDScript

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Space"):
		launch_main()
		get_tree().change_scene_to_file("res://Escenas/SceneHandler/scene_handler.tscn")

func launch_main() -> int:
	var pid := OS.create_process(
		OS.get_executable_path(),
		[]
	)
	return pid
