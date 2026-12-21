extends AudioStreamPlayer

@onready var a2d = $Area2D
@export var playAnimName = ""
@export var animationPlayer: AnimationPlayer
var played = false

func _ready() -> void:
	if a2d:
		a2d.body_entered.connect(_on_start)
	finished.connect(_on_end)

func _on_start(b): 
	if not b.is_in_group("player") or played:
		return
	played = true
	for a in get_tree().get_nodes_in_group("exclusiveTutorialAudio"):
		a.stop()
	play() 
	if animationPlayer and playAnimName != "":
		animationPlayer.play(playAnimName)

func _on_end():
	for b in get_children():
		if b != Area2D:
			b.call_deferred("queue_free")
