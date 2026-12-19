class_name SaveData
extends RefCounted
## Reads and writes the local high score in Godot's user data folder.

const SAVE_PATH: String = "user://run_and_gun_save.cfg"
const SCORE_SECTION: String = "scores"
const HIGH_SCORE_KEY: String = "high_score"


static func load_high_score() -> int:
	var config := ConfigFile.new()
	var error: Error = config.load(SAVE_PATH)
	if error != OK:
		return 0
	return int(config.get_value(SCORE_SECTION, HIGH_SCORE_KEY, 0))


static func record_score(score: int) -> int:
	var config := ConfigFile.new()
	var error: Error = config.load(SAVE_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		return load_high_score()
	var high_score: int = int(config.get_value(SCORE_SECTION, HIGH_SCORE_KEY, 0))
	if score > high_score:
		high_score = score
		config.set_value(SCORE_SECTION, HIGH_SCORE_KEY, high_score)
		config.save(SAVE_PATH)
	return high_score
