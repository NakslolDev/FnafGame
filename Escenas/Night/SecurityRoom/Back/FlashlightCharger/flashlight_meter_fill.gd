extends TextureProgressBar

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void: # No merece la pena intentar hacerlo con señales
	if not visible: return
	value = Global.linterna_bateria
