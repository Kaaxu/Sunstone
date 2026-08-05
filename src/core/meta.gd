extends Node
## Autoload singleton "Meta": owns the persistent MetaState and its save file.
## Alarm rises only when a warning is delivered to Meridia (Bible §14).

const SAVE_PATH := "user://sunstone_save.json"

var state: MetaState


func _ready() -> void:
	state = _load()


func _load() -> MetaState:
	if FileAccess.file_exists(SAVE_PATH):
		var text := FileAccess.get_file_as_string(SAVE_PATH)
		var parsed: Variant = JSON.parse_string(text)
		if typeof(parsed) == TYPE_DICTIONARY:
			return MetaState.from_dict(parsed)
	return MetaState.new()


func save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(state.to_dict(), "\t"))
		f.close()


func note_attempt() -> void:
	state.runs_attempted += 1
	save()


## A warning reached Meridia — raise the Alarm and persist.
func add_delivery() -> void:
	state.runs_delivered += 1
	state.alarm = min(state.alarm_max, state.alarm + 1)
	save()


## Flavor for the current Alarm level — the capital slowly being roused.
func alarm_flavor() -> String:
	var a := state.alarm
	var m := state.alarm_max
	if a <= 0:
		return "Meridia dismisses the frontier's panic. No one at court will hear it."
	if a >= m:
		return "Meridia is roused at last. The call goes out to reach King Aurel."
	if a <= 2:
		return "A few messengers have reached Meridia. The council frowns and moves on."
	if a <= 5:
		return "The reports are piling up. Some at court begin to listen."
	if a <= 8:
		return "Meridia can no longer dismiss the warnings. Soldiers are being readied."
	return "The court is nearly convinced. One more voice may tip them."
