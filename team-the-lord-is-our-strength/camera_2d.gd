extends Camera2D

var player
var follow_offset = 300

func _ready():
	player = get_node("../Player")
	
	# Set camera properties
	enabled = true
	if has_method("set_position_smoothing_enabled"):
		set_position_smoothing_enabled(true)
		set_position_smoothing_speed(5.0)

func _process(delta):
	if player:
		# Follow player horizontally only
		global_position.x = player.global_position.x + follow_offset
		global_position.y = 300  # Fixed height - adjust based on your ground level
