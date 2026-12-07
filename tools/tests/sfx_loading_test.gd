extends TestCase
## Test: the Sfx autoload finds sound files in the subfolders of
## Audio/SFX/ (Interface/, Items/, ...), not just the top folder.
## Scene: tools/tests/sfx_loading_test.tscn

## Every name in Sfx.SOUNDS that has at least one file in the repo. All of
## them do today; a name whose files are all missing would show up as a
## failure here, so remove it from this list only if its files really go.
const EXPECTED_MISSING: Array[StringName] = []


func _ready() -> void:
	for sound_name in Sfx.SOUNDS:
		if sound_name in EXPECTED_MISSING:
			continue
		check(Sfx.has_sound(sound_name), "'%s' found under Audio/SFX/" % sound_name)
	# a sound with variants loads all of them (ui_tap, ui_tap_2, ui_tap_3)
	check(Sfx._streams[&"ui_tap"].size() == 3, "ui_tap: 3 variants loaded")
	# quest_travel plus _2 to _4 (a `_1` file would be skipped: variants start at _2)
	check(Sfx._streams[&"quest_travel"].size() == 4, "quest_travel: 4 files loaded")
	# nothing is left loose in the top folder: each sound sits in a subfolder
	for entry in ResourceLoader.list_directory(Sfx.SOUND_FOLDER):
		check(entry.ends_with("/") or not entry.get_extension() in Sfx.EXTENSIONS,
				"'%s' is in a group subfolder, not loose in Audio/SFX/" % entry)
	finish()
