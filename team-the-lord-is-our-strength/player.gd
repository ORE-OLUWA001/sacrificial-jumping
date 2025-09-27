extends CharacterBody2D

const JUMP_VELOCITY = -500.0
const GRAVITY = 1200.0

var lives = 3
var is_crouching = false
var can_double_jump = false
var has_double_jumped = false
var original_collision_size = Vector2()
var hit_obstacles = []  # Track obstacles we've already hit
var invincible = false
var invincible_timer = 0.0
var invincible_duration = 1.0

signal player_died
signal lives_changed(new_lives)

func _ready():
	# Store original collision shape size
	if $CollisionShape2D.shape:
		original_collision_size = $CollisionShape2D.shape.size
	
	# Set pause mode to pausable
	process_mode = Node.PROCESS_MODE_PAUSABLE
	
	emit_signal("lives_changed", lives)

func _physics_process(delta):
	# Don't process movement when paused
	if get_tree().paused:
		return
	
	# Handle invincibility timer
	if invincible:
		invincible_timer -= delta
		if invincible_timer <= 0:
			invincible = false
			modulate.a = 1.0  # Make fully visible again
	
	# Get speed from GameManager
	var game_manager = get_node("../GameManager")
	if game_manager and game_manager.has_method("get_current_speed"):
		velocity.x = game_manager.get_current_speed()
	else:
		velocity.x = 300  # Fallback speed
	
	# Add gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	
	# Handle input
	handle_input()
	
	# Move the character
	move_and_slide()
	
	# Check for collision with obstacles (only if not invincible)
	if not invincible:
		check_obstacle_collisions()
	
	# Check if player fell off the world
	check_fall_off()
	
	# Reset double jump when on floor
	if is_on_floor():
		can_double_jump = true
		has_double_jumped = false
	
	# Clean up hit obstacles list (remove obstacles that are far behind)
	cleanup_hit_obstacles()

func handle_input():
	# Don't handle input when paused
	if get_tree().paused:
		return
		
	# Jump (Up Arrow) 
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		can_double_jump = true
	
	# Double Jump (Spacebar)
	elif Input.is_action_just_pressed("double_jump") and can_double_jump and not has_double_jumped:
		velocity.y = JUMP_VELOCITY
		has_double_jumped = true
		can_double_jump = false
	
	# Crouch (Down Arrow)
	is_crouching = Input.is_action_pressed("crouch")
	update_collision_shape()

func update_collision_shape():
	if not $CollisionShape2D.shape:
		return
		
	if is_crouching:
		# Make collision smaller when crouching
		$CollisionShape2D.shape.size = Vector2(original_collision_size.x, original_collision_size.y * 0.5)
		if has_node("Sprite2D"):
			$Sprite2D.scale.y = 0.5
	else:
		# Restore normal size
		$CollisionShape2D.shape.size = original_collision_size
		if has_node("Sprite2D"):
			$Sprite2D.scale.y = 1.0

func check_obstacle_collisions():
	for index in get_slide_collision_count():
		var collision = get_slide_collision(index)
		var body = collision.get_collider()
		
		if body and body.is_in_group("obstacles"):
			# Check if we haven't hit this specific obstacle before
			if not body in hit_obstacles:
				hit_obstacles.append(body)
				take_damage()
				print("Hit obstacle: ", body.name, "! Lives remaining: ", lives)
				break  # Only process one collision per frame

func cleanup_hit_obstacles():
	# Remove obstacles that are far behind the player or have been freed
	var player_x = global_position.x
	for i in range(hit_obstacles.size() - 1, -1, -1):  # Iterate backwards
		var obstacle = hit_obstacles[i]
		if not is_instance_valid(obstacle) or obstacle.global_position.x < player_x - 500:
			hit_obstacles.remove_at(i)

func take_damage():
	if invincible:
		return
		
	lives -= 1
	emit_signal("lives_changed", lives)
	
	# Start invincibility period
	invincible = true
	invincible_timer = invincible_duration
	
	# Visual feedback (flash red and semi-transparent)
	modulate = Color.RED
	modulate.a = 0.6
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(1, 1, 1, 0.6), 0.3)
	
	# Check for game over
	if lives <= 0:
		emit_signal("player_died")

func check_fall_off():
	# Check if fallen below ground level
	if global_position.y > 600:  # Adjust based on your ground position
		print("Player fell off the world!")
		game_over_by_falling()
		return
	
	# Check if player fell behind camera
	var camera = get_node("../Camera2D")
	if camera and global_position.x < camera.global_position.x - 600:
		print("Player fell behind!")
		game_over_by_falling()

func game_over_by_falling():
	# Immediate game over
	lives = 0
	emit_signal("lives_changed", lives)
	emit_signal("player_died")
