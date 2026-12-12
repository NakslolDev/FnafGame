extends Node

@export var character_chica: CharacterBody2D
@export var camera_2d: Camera2D

@export var far: Area2D
@export var gift: Sprite2D
@export var gift_tp: Node2D
func _physics_process(_delta: float) -> void:
	if not far.get_overlapping_bodies().has(character_chica):
		gift.global_position = gift_tp.global_position


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body != character_chica: return
	character_chica.stop = true
	camera_2d.change_rad(0.0)
	sequence()

func sequence():
	pass
