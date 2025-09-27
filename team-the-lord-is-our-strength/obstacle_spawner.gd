extends Node2D

var obstacle_scenes = []
var spawn_timer = 0.0
var spawn_interval = 2.0
var min_spawn_interval = 0.5
var spawn_distance = 800  # Distance ahead of player to spawn
var last_obstacle_x = 0
var obstacle_counter = 0  # Give each obstacle a unique ID

func _ready():
	# Load obstacle scenes
	obstacle_scenes.append(preload("res://JumpObstacle.tscn"))
	obstacle_scenes.append(preload("res://CrouchObstacle.tscn"))  
	obstacle_scenes.append(preload("res://DoubleJumpObstacle.tscn"))
	obstacle_scenes.append(preload("res://SacrificeObstacle.tscn"))
	
	# Set process mode to be pausable
	process_mode = Node.PROCESS_MODE_PAUSABLE

func _process(delta):
	if get_tree().paused:
		return
		
	var game_manager = get_node("../GameManager")
	var player = get_node("../Player")
	
	if game_manager and player and not game_manager.is_game_over:
		spawn_timer += delta
		if spawn_timer >= spawn_interval:
			spawn_obstacle()
			spawn_timer = 0.0
			
		# Clean up old obstacles that are far behind player
		cleanup_old_obstacles()

func spawn_obstacle():
	var player = get_node("../Player")
	if not player:
		return
		
	var obstacle_scene
	var spawn_x = player.global_position.x + spawn_distance
	
	# Ensure minimum distance between obstacles
	if spawn_x < last_obstacle_x + 200:
		spawn_x = last_obstacle_x + 200
	
	# 65% normal obstacles, 35% sacrifice obstacles
	if randf() < 0.65:
		# Pick random normal obstacle
		obstacle_scene = obstacle_scenes[randi() % 3]
	else:
		# Sacrifice obstacle
		obstacle_scene = obstacle_scenes[3]
	
	var obstacle = obstacle_scene.instantiate()
	get_parent().add_child(obstacle)
	
	# Give obstacle a unique name
	obstacle_counter += 1
	obstacle.name = obstacle.name + "_" + str(obstacle_counter)
	
	# Vary spawn height slightly for variety
	var spawn_y = 350 + randf_range(-20, 20)  # Adjust based on your ground level
	obstacle.global_position = Vector2(spawn_x, spawn_y)
	
	last_obstacle_x = spawn_x
	
	# Set obstacle speed to match game speed
	var game_manager = get_node("../GameManager")
	if game_manager:
		obstacle.speed = game_manager.get_current_speed()

func cleanup_old_obstacles():
	var player = get_node("../Player")
	if not player:
		return
		
	# Remove obstacles that are far behind the player
	var cleanup_distance = player.global_position.x - 800
	
	for child in get_parent().get_children():
		if child.is_in_group("obstacles") and child.global_position.x < cleanup_distance:
			child.queue_free()

func decrease_spawn_interval():
	spawn_interval = max(min_spawn_interval, spawn_interval - 0.08)
	print("Spawn interval decreased to: ", spawn_interval)
