extends Node2D

@export var monitor_label: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sync_labels()

func sync_labels():
	for key in Global.energia_consumption.keys():
		if key == "max" or key == "total": continue
		elif key == "Heater" or key == "Especial":
			pass
		else:
			pass
