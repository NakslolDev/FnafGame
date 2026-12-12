extends Camera2D

@export var character_chica: CharacterBody2D

const speed := 1.0
var radius := 20.0

func _process(delta: float) -> void:
	if character_chica.position.x < position.x - radius:
		position.x -= delta * speed * absf(character_chica.position.x - (position.x - radius))
	if character_chica.position.x > position.x + radius:
		position.x += delta * speed * absf(character_chica.position.x - (position.x + radius))
	
	if character_chica.position.y < position.y - radius:
		position.y -= delta * speed * absf(character_chica.position.y - (position.y - radius))
	if character_chica.position.y > position.y + radius:
		position.y += delta * speed * absf(character_chica.position.y - (position.y + radius))


func change_rad(value: float):
	var tween: Tween = create_tween()
	tween.tween_property(self, "radius", value, 5.0)
