extends PanelContainer

@export var board_id := Score.BOARD_ID
@export var limit := 10

const RANK_WIDTH := 50
const SCORE_WIDTH := 110
const MEDAL_COLORS := {
	1: Color("#FFD700"),
	2: Color("#C0C0C0"),
	3: Color("#CD7F32"),
}
const ROW_ALT_COLOR := Color(1, 1, 1, 0.04)
const ME_COLOR := Color(1.0, 0.85, 0.3, 0.18)

@onready var rows: VBoxContainer = %Rows
@onready var status_label: Label = %Status
@onready var refresh_button: Button = %RefreshButton


func _ready() -> void:
	refresh_button.pressed.connect(refresh)
	refresh()


func _process(delta: float):
	var ty = get_tree().get_first_node_in_group("thats_you")
	if ty:
		ty.rotation_degrees = sin(Time.get_ticks_msec()/220.0)*6.0


func refresh() -> void:
	for child in rows.get_children():
		child.queue_free()

	status_label.text = "Loading..."
	status_label.show()
	refresh_button.disabled = true

	var result = await Leadr.get_scores(board_id, limit)

	if not is_inside_tree():
		return
	refresh_button.disabled = false

	if not result.is_success:
		status_label.text = "Error."
		return

	var items: Array = result.data.items
	if items.is_empty():
		status_label.text = "There are no entries yet!"
		return

	status_label.hide()

	var header := _make_row("#", "Player", "Score", Color.TRANSPARENT, null, false, 16)
	rows.add_child(header)
	rows.add_child(HSeparator.new())

	for i in items.size():
		var score = items[i]
		var is_me: bool = score.player_name == Score.username

		var bg := Color.TRANSPARENT
		if is_me:
			bg = ME_COLOR
		elif i % 2 == 1:
			bg = ROW_ALT_COLOR

		rows.add_child(_make_row(
			"#%d" % score.rank,
			str(score.player_name),
			str(int(score.value)),
			bg,
			MEDAL_COLORS.get(score.rank),
			is_me
		))


func _make_row(rank_text: String, name_text: String, value_text: String,
		bg_color: Color, rank_color = null, is_me := false, fsize:=24) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.set_corner_radius_all(4)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	
	panel.add_theme_stylebox_override("panel", style)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)

	var rank_label := _make_label(rank_text, RANK_WIDTH, HORIZONTAL_ALIGNMENT_LEFT, fsize)
	if rank_color is Color:
		rank_label.add_theme_color_override("font_color", rank_color)
	row.add_child(rank_label)

	var name_label := _make_label(name_text, 0, HORIZONTAL_ALIGNMENT_LEFT, fsize)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(name_label)

	if is_me:
		var you_label := Label.new()
		you_label.add_to_group("thats_you")
		you_label.text = "That's you!"
		you_label.add_theme_color_override("font_color", Color("#FFD700"))
		you_label.add_theme_font_size_override("font_size", 14)
		you_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		you_label.resized.connect(func(): you_label.pivot_offset = you_label.size / 2)
		row.add_child(you_label)

	row.add_child(_make_label(value_text, SCORE_WIDTH, HORIZONTAL_ALIGNMENT_RIGHT, fsize))
	return panel


func _make_label(text: String, min_width: int, align: HorizontalAlignment, fsize:=24) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.custom_minimum_size.x = min_width
	label.add_theme_font_size_override("font_size", fsize)
	return label
