extends CanvasLayer

var is_paused = false

func _ready():
	# Initialize UI with hearts
	update_lives(3)  # Start with 3 lives
	$GameplayUI/DistanceLabel.text = "0 yards"  
	$GameplayUI/HighScoreLabel.text = "Best: " + str(SaveSystem.high_score) + " yards"
	
	# Hide screens
	$PauseScreen.hide()
	$GameOverScreen.hide()
	
	# Connect buttons - check if they exist first
	connect_buttons()

func connect_buttons():
	if has_node("GameplayUI/PauseButton"):
		$GameplayUI/PauseButton.pressed.connect(_on_pause_pressed)
	
	if has_node("PauseScreen/PauseContainer/ResumeButton"):
		$PauseScreen/PauseContainer/ResumeButton.pressed.connect(_on_resume_pressed)
	
	if has_node("PauseScreen/PauseContainer/RestartButton"):
		$PauseScreen/PauseContainer/RestartButton.pressed.connect(_on_restart_pressed)
	
	if has_node("GameOverScreen/GameOverContainer/RestartButton"):
		$GameOverScreen/Container/RestartButton.pressed.connect(_on_restart_pressed)

func _input(event):
	# Allow ESC key to pause/resume
	if event.is_action_pressed("ui_cancel"):
		if is_paused:
			resume_game()
		else:
			pause_game()

func _on_pause_pressed():
	pause_game()

func _on_resume_pressed():
	resume_game()

func _on_restart_pressed():
	resume_game()  # Ensure game is unpaused before restart
	var game_manager = get_node("../GameManager")
	if game_manager:
		game_manager.restart_game()

func pause_game():
	if not is_paused:
		is_paused = true
		get_tree().paused = true
		$PauseScreen.show()
		if has_node("GameplayUI/PauseButton"):
			$GameplayUI/PauseButton.text = "▶ RESUME"

func resume_game():
	if is_paused:
		is_paused = false
		get_tree().paused = false
		$PauseScreen.hide()
		if has_node("GameplayUI/PauseButton"):
			$GameplayUI/PauseButton.text = "⏸ PAUSE"

func update_lives(lives_count):
	var hearts_text = get_heart_display(lives_count)
	$GameplayUI/LivesLabel.text = hearts_text

func get_heart_display(lives_count):
	var hearts = ""
	# Add filled hearts for remaining lives
	for i in range(lives_count):
		hearts += "❤️"
	# Add empty hearts for lost lives
	for i in range(3 - lives_count):
		hearts += "🤍"
	return hearts

func update_distance(distance):
	$GameplayUI/DistanceLabel.text = str(distance) + " yards"

func show_game_over(final_distance, high_score, is_new_record):
	# Make sure game is unpaused when showing game over
	if is_paused:
		resume_game()
	
	$GameOverScreen.show()
	
	# Update game over screen text - check if nodes exist
	if has_node("GameOverScreen/Container/FinalDistance"):
		$GameOverScreen/Container/FinalDistance.text = "Distance: " + str(final_distance) + " yards"
	
	if has_node("GameOverScreen/Container/HighScore"):
		$GameOverScreen/Container/HighScore.text = "Best: " + str(high_score) + " yards"
	
	if has_node("GameOverScreen/Container/NewHighScoreLabel"):
		if is_new_record:
			$GameOverScreen/Container/NewHighScoreLabel.show()
		else:
			$GameOverScreen/Container/NewHighScoreLabel.hide()
