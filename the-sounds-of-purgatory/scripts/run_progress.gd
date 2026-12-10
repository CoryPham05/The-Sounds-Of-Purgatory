extends Node

# Currently going to do half of a heart. 
# More bosses = more fragments of hearts
signal heart_progress_changed(halves_collected: int)

var heart_halves: int = 0
const MAX_HEART_HALVES: int = 2
var last_frame: int = -1


func collect_heart_half() -> void: 
	var current_frame := Engine.get_process_frames()
	if current_frame == last_frame:
		return
	if heart_halves >= MAX_HEART_HALVES:
		return
	
	last_frame = current_frame
	heart_halves += 1
	heart_progress_changed.emit(heart_halves)
	
	print("Heart fragments collected: ", heart_halves, "/", MAX_HEART_HALVES)
	
func has_complete_heart() -> bool:
	return heart_halves >= MAX_HEART_HALVES

func reset_progress() -> void:
	heart_halves = 0
	last_frame = -1
	heart_progress_changed.emit(heart_halves)
