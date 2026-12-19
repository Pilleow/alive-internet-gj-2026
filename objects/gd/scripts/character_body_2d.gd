extends CharacterBody2D

## Wysokość skoku w pikselach (100 = jeden blok)
@export var jump_height := 150.0
## Czas w powietrzu jednego skoku, w sekundach
@export var jump_air_time := 0.7
## Maksymalna prędkość spadania
@export var max_fall_speed := 1500.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var floor_part = $FloorPart

var gravity := 0.0
var jump_velocity := 0.0
var rotation_speed := 0.0
var start_y := 0.0

# Poziom ustawia plr.dead = false przy resecie — wtedy gracz się odradza.
var dead := false:
	set(value):
		var was_dead := dead
		dead = value
		if was_dead and not dead and is_node_ready():
			_respawn()


func _ready() -> void:
	var half_time := jump_air_time / 2.0
	gravity = 2.0 * jump_height / (half_time * half_time)
	jump_velocity = gravity * half_time
	rotation_speed = PI / jump_air_time   # pół obrotu na jeden skok
	start_y = position.y


func _physics_process(delta: float) -> void:
	if dead:
		return

	floor_part.emitting = is_on_floor()
	if is_on_floor():
		sprite.rotation = wrapf(snappedf(sprite.rotation, PI / 2.0), 0.0, TAU)
		if Input.is_action_pressed("jump"):
			velocity.y = -jump_velocity
	else:
		velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)
		sprite.rotation += rotation_speed * delta

	move_and_slide()

	# Uderzenie przodem w ścianę bloku = śmierć
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_normal().x < -0.7:
			_player_death()
			return


func _player_death() -> void:
	if dead:
		return
	$Dead.play()
	$DeadPart.emitting = true
	$FloorPart.emitting = false
	dead = true
	velocity = Vector2.ZERO
	sprite.visible = false


func _respawn() -> void:
	position.y = start_y
	velocity.y = 0.0
	sprite.rotation = 0.0
	sprite.visible = true
