class_name TimingJudge
extends RefCounted

enum TimingGrade{
	MISS,
	GOOD,
	PERFECT,
}

# In milliseconds
const GOOD_WINDOW : float = 100.0
const PERFECT_WINDOW : float = 50.0

static func evaluate(timeline_ms : float, last_beat_ms : float, tempo : float) -> TimingGrade:
	var beat_duration_ms : float = 60000.0 / tempo
	
	var time_since_last_beat : float = timeline_ms - last_beat_ms
	
	var nearest_beat = round(time_since_last_beat / beat_duration_ms)
	
	var error_ms = abs(time_since_last_beat - (nearest_beat * beat_duration_ms))
	
	if error_ms <= PERFECT_WINDOW:
		return TimingGrade.PERFECT
	elif error_ms <= GOOD_WINDOW:
		return TimingGrade.GOOD
	else:
		return TimingGrade.MISS
