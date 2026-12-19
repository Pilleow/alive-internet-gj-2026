extends Label

var level
var fsize := 72.0
var dest_fsize := 72.0
var max_fsize := 86.0
var max_fsize_diff := max_fsize - dest_fsize

func _ready() -> void:
	Events.delivery_completed.connect(update_score)
	call_deferred("init")
	Events.map_updated.connect(_on_map_updated)

func init() -> void:
	level = get_tree().current_scene as Level
	if level:
		text = "0/" + str(level.total_deliveryAreas)
	else:
		get_tree().create_timer(0.1).timeout.connect(init)

func _physics_process(delta: float) -> void:
	if not is_equal_approx(fsize, dest_fsize):
		var d = abs(fsize - dest_fsize)
		fsize = move_toward(fsize, dest_fsize, d/15.0)
		add_theme_font_size_override("font_size", roundi(fsize))
		modulate.s = (d / max_fsize_diff * 99.0 + 1.0) / 100.0

func _on_map_updated():
	update_score_deff()

func update_score():
	call_deferred("update_score_deff")

func update_score_deff():
	if level:
		Audio.play_random_sfx("res://assets/sfx/deliveries/numUpdate/", -10)
		text = str(level.total_delivered) + "/" + str(level.total_deliveryAreas)
		fsize = max_fsize
