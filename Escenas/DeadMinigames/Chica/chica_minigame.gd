extends Node

@onready var dm_loader: Node = get_parent()

func _ready() -> void:
	exit_blackout.visible = true
	exit_blackout.modulate.a = 0.0
	jumpscare.visible = false
	blue_screen.visible = false
	#end_scene()

@export var camera_2d: Camera2D
@export var character_chica: CharacterBody2D
@export var position: Node2D
@export var exit_blackout: Sprite2D
@export var map: Node
func _on_no_exit_body_entered(body: Node2D) -> void:
	if body != character_chica: return
	character_chica.global_position.y = position.global_position.y #no hago locate to para no triggerear la señal
	if exit_blackout.modulate.a < 1.0: exit_blackout.modulate.a += 0.2
	if exit_blackout.modulate.a >= 1.0: map.free_exit()

func _on_character_chica_teleported() -> void:
	if exit_blackout.modulate.a > 0.0:
		exit_blackout.modulate.a = 0.0
		character_chica.locate_x(position)
		map.unfree_exit()

@export var chara_position: Node2D
@export var blood: Sprite2D
const CAMERA_END_POSITION := Vector2(-240, 0)
func end_scene():
	character_chica.locate_to(chara_position)
	character_chica.limit_movement_cutscene()
	camera_2d.position = CAMERA_END_POSITION
	blood.start()

@export var jumpscare: Sprite2D
func _on_jumpscare_body_entered(body: Node2D) -> void:
	if body != character_chica: return
	character_chica.stop = true

	await get_tree().create_timer(0.25).timeout

	jumpscare.visible = true

	await get_tree().create_timer(2.0).timeout
	
	dm_loader.complete()

@export var blue_screen: Sprite2D
func close_error():

	await get_tree().create_timer(1.25).timeout
	blue_screen.visible = true

	Global.create_chica_temporal_file()
	await get_tree().create_timer(2.5).timeout

	dm_loader.scene_handler.close_game()
	#get_tree().quit()
