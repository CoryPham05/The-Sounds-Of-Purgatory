class_name TimingJudge
extends RefCounted

enum TimingGrade{
	MISS,
	GOOD,
	PERFECT,
}

static func evaluate(
	timeline_ms : float, 
	last_beat_ms : float, 
	tempo : float,
	good_window_ms: float,
	perfect_window_ms: float
	) -> TimingGrade:
	var beat_duration_ms : float = 60000.0 / tempo
	
	var time_since_last_beat : float = timeline_ms - last_beat_ms
	
	var nearest_beat = round(time_since_last_beat / beat_duration_ms)
	
	var error_ms = abs(time_since_last_beat - (nearest_beat * beat_duration_ms))
	
	if(good_window_ms <= perfect_window_ms):
		good_window_ms = perfect_window_ms
	
	if error_ms <= perfect_window_ms:
		return TimingGrade.PERFECT
	elif error_ms <= good_window_ms:
		return TimingGrade.GOOD
	else:
		return TimingGrade.MISS
