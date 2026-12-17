extends Node2D

func _ready() -> void:
	print(OS.get_user_data_dir())
	# Check the SDK initialized correctly
	if not Leadr.is_initialized():
		push_error("LEADR SDK not initialized - check your settings")
		return

	# Fetch your game's boards to verify the connection
	var result := await Leadr.get_boards()
	if result.is_success:
		print("Connected to LEADR! Found %d boards:" % result.data.items.size())
		for board in result.data.items:
			print("  - %s (%s)" % [board.name, board.slug])
	else:
		push_error("Failed to connect: %s" % result.error.message)

var t = 0

func _process(delta: float) -> void:
	t += delta
	if t > 1.1:
		_on_level_complete(t, "test")
		t = -1000000

func _on_level_complete(final_score: int, player_name: String) -> void:
	var board_id := "brd_7a8fc107-482e-4b1d-9744-0a1e9f838c80"
	var result := await Leadr.submit_score(board_id, final_score, player_name)
	if result.is_success:
		var score: LeadrScore = result.data
		print("Score submitted! You ranked #%d" % score.rank)
	else:
		push_error("Failed to submit score: %s" % result.error.message)
