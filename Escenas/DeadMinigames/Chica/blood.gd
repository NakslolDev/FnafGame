extends Sprite2D

@export var timer: Timer

func _ready() -> void:
	visible = false

func start():
	timer.start()

func _on_timer_timeout() -> void:
	if not visible:
		visible = true
		timer.start()
	elif frame < hframes * vframes - 1:
		frame += 1
		timer.start()
