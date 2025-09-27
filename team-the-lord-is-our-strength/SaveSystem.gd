extends Node

const SAVE_FILE = "user://highscore.save"
var high_score = 0

func _ready():
	load_high_score()

func save_high_score(score):
	var file = FileAccess.open(SAVE_FILE, FileAccess.WRITE)
	if file == null:
		print("Failed to save high score")
		return
	
	file.store_32(score)
	file.close()
	print("High score saved: ", score)

func load_high_score():
	if not FileAccess.file_exists(SAVE_FILE):
		high_score = 0
		return
	
	var file = FileAccess.open(SAVE_FILE, FileAccess.READ)
	if file == null:
		print("Failed to load high score")
		return
	
	high_score = file.get_32()
	file.close()
	print("High score loaded: ", high_score)

func update_high_score(new_score):
	if new_score > high_score:
		high_score = new_score
		save_high_score(high_score)
		return true
	return false
