class_name MetaState
extends RefCounted
## Persistent progress that survives across runs and sessions (Section 7b: the
## Alarm meta-arc). Saved as plain data by the Meta autoload. A run (RunState) is
## transient; this is what carries between them.

var alarm: int = 0          # rises only on delivered warnings (Bible §14)
var alarm_max: int = 10
var runs_attempted: int = 0
var runs_delivered: int = 0


func to_dict() -> Dictionary:
	return {
		"alarm": alarm,
		"alarm_max": alarm_max,
		"runs_attempted": runs_attempted,
		"runs_delivered": runs_delivered,
	}


static func from_dict(d: Dictionary) -> MetaState:
	var m := MetaState.new()
	m.alarm = int(d.get("alarm", 0))
	m.alarm_max = int(d.get("alarm_max", 10))
	m.runs_attempted = int(d.get("runs_attempted", 0))
	m.runs_delivered = int(d.get("runs_delivered", 0))
	return m
