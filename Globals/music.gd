extends Node


## The drop-in folder. Music files are found by name at startup, so they're
## loaded by res:// path (they have no uid until someone drops them in).
const MUSIC_FOLDER := "res://Audio/Music"
## File types looked for, in order.
const EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
## The audio bus songs play on.
const BUS := &"Music"

const SONGS := {
	&"Guildmaster'sTheme":{"volume_db": 0.0},
	&"DemonKing'sTheme":{"volume_db": 0.0},
}

var _streams := {}

func _ready() -> void:
	# keep playing while the tree is paused (sounds belong to the UI)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_songs()

func _load_songs() -> void:
	for song_name in SONGS:
		var found: Array[AudioStream] = []
		var stream := _find_stream(String(song_name))
		if stream != null:
			found.append(stream)
		_streams[song_name] = found
		

## The first file named `base_name` with one of EXTENSIONS, or null.
func _find_stream(base_name: String) -> AudioStream:
	for extension in EXTENSIONS:
		var path := "%s%s.%s" % [MUSIC_FOLDER, base_name, extension]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return null
