extends Node2D

@export var character_chica: CharacterBody2D
@export var walk := 10
@export var walk_direction: Vector2 = Vector2.RIGHT
@export var timer: Timer
@export var foxy: Sprite2D
@export var bonnie_kid: Sprite2D

var walking := false
var walking_count := 0
@export var walk_time := 0.25
@export var walk_count_limit := 2
const WALK_SPEED := 2

@export var do_nothing := false

var state_ready := true
func do_unready():
	visible = false
	state_ready = false

func do_ready():
	visible = true
	state_ready = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer.timeout.connect(next_sprite)
	character_chica.teleported.connect(delete)

func next_sprite():
	next_sprite_foxy()
	next_sprite_bonnie_kid()
	if walking_count >= walk_count_limit:
		walking_count = 0
		walk += 1
		if is_instance_valid(foxy): foxy.position += walk_direction * WALK_SPEED
		if is_instance_valid(bonnie_kid): bonnie_kid.position += walk_direction * WALK_SPEED
	else:
		walking_count += 1

func next_sprite_foxy():
	if not is_instance_valid(foxy): return
	if foxy.frame < foxy.vframes - 1:
		foxy.frame += 1
	else:
		foxy.frame = 1

func next_sprite_bonnie_kid():
	if not is_instance_valid(bonnie_kid): return
	if bonnie_kid.frame < bonnie_kid.hframes - 2:
		bonnie_kid.frame += 1
	else:
		bonnie_kid.frame = 0

func start_walk():
	timer.wait_time = walk_time
	walking = true
	walking_count = 3
	if do_nothing: return
	#next_sprite()
	timer.start()


func _on_start_body_entered(body: Node2D) -> void:
	if body != character_chica: return
	if not state_ready: return
	start_walk()

func delete():
	if walking: queue_free()
