extends Node

@export var base_speed = 300
@export var speed_increase_per_100_yards = 50

var current_speed = 300
var distance_traveled = 0.0
var is_game_over = false
var last_speed_milestone = 0
var player

func _ready():
	current_speed = base_speed
	# Set up pause handling
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect to player after a brief delay
	call_deferred("setup_player_connection")

func setup_player_connection():
	player = get_node("../Player")
	if player:
		player.player_died.connect(_on_player_died)
		player.lives_changed.connect(_on_lives_changed)

func _process(delta):
	# Only update game logic if not paused and game is running
	if not get_tree().paused and not is_game_over and player:
		# Update distance
		distance_traveled += (current_speed * delta) / 10
		
		# Update UI
		var ui = get_node("../UI")
		if ui and ui.has_method("update_distance"):
			ui.update_distance(int(distance_traveled))
		
		# Check for speed increases every 100 yards
		var current_milestone = int(distance_traveled / 100) * 100
		if current_milestone > last_speed_milestone and current_milestone > 0:
			increase_speed()
			last_speed_milestone = current_milestone

func get_current_speed():
	return current_speed

func increase_speed():
	current_speed += speed_increase_per_100_yards
	print("Speed increased! New speed: ", current_speed)
	
	# Increase obstacle spawn rate
	var spawner = get_node("../ObstacleSpawner")
	if spawner and spawner.has_method("decrease_spawn_interval"):
		spawner.decrease_spawn_interval()
	
	# Update all existing obstacles to new speed
	update_obstacle_speeds()

func update_obstacle_speeds():
	for child in get_parent().get_children():
		if child.is_in_group("obstacles") and child.has_method("set_speed"):
			child.set_speed(current_speed)

func _on_player_died():
	game_over()

func _on_lives_changed(new_lives):
	var ui = get_node("../UI")
	if ui and ui.has_method("update_lives"):
		ui.update_lives(new_lives)
	distance_traveled += 100

func game_over():
	get_tree().paused = true
	is_game_over = true
	var final_distance = int(distance_traveled)
	
	# Check for new high score
	var is_new_high_score = SaveSystem.update_high_score(final_distance)
	
	# Show game over screen
	var ui = get_node("../UI")
	if ui and ui.has_method("show_game_over"):
		ui.show_game_over(final_distance, SaveSystem.high_score, is_new_high_score)

func restart_game():
	# Reset game state
	is_game_over = false
	distance_traveled = 0.0
	current_speed = base_speed
	last_speed_milestone = 0
	
	# Reload the scene
	get_tree().paused = false  # Ensure not paused
	get_tree().reload_current_scene()
