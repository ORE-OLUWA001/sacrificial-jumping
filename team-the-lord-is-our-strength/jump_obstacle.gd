extends StaticBody2D

var speed = 300

func _ready():
	add_to_group("obstacles")
	
	# Set process mode to be pausable
	process_mode = Node.PROCESS_MODE_PAUSABLE
	
	# Connect visibility notifier if it exists
	if has_node("VisibilityNotifier2D"):
		$VisibilityNotifier2D.screen_exited.connect(_on_screen_exited)
	
	print("Obstacle created: ", name)

func _process(delta):
	if get_tree().paused:
		return
		
	# Move obstacle to the left
	global_position.x -= speed * delta

func set_speed(new_speed):
	speed = new_speed

func _on_screen_exited():
	print("Obstacle removed: ", name)
	queue_free()
