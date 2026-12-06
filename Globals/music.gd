## Music autoload (Globals/music.tscn): the background music and the hall's
## ambience. Both play while the player plans the day, fade out when End Day
## is pressed, and fade back in when the next day starts.
##
## The tracks are set in the Inspector on Globals/music.tscn (planning_song,
## boss_song, and the Ambience player's stream), so swapping a song is a drag
## and drop there. The songs and the ambience are imported with loop on.
##
## hall_main calls start_planning(is_boss_day) at the start of each day (and
## when the hall opens on a planning day), and stop_planning() when the night
## falls or the run ends. On a boss day (HallRules.BOSS_DAYS) boss_song plays
## instead of planning_song.
##
## Why an autoload (and not run state on HallMain): the music isn't part of the
## run, and this node survives the scene reload that starts a new run.
extends Node

## The song for an ordinary day's planning.
@export var planning_song: AudioStream
## The song for a major (boss) quest day's planning.
@export var boss_song: AudioStream
## How long a fade in takes, in seconds.
@export_range(0.0, 10.0, 0.1, "suffix:s") var fade_in_seconds := 2.0
## How long a fade out takes, in seconds.
@export_range(0.0, 10.0, 0.1, "suffix:s") var fade_out_seconds := 1.5

# ---- NODES
## Song: plays planning_song or boss_song. Its volume_db (set in the Inspector) is
## the full volume the fades reach.
@onready var _music: AudioStreamPlayer = %Song
## Plays the background ambience. Its volume_db is the full volume too.
@onready var _ambience: AudioStreamPlayer = %Ambience

## Each player's volume_db as authored in the scene (its full volume).
var _full_volume_db := {}
## The running fade, killed when a new one starts.
var _fade: Tween
## How loud both players are right now, from 0 (silent) to 1 (full volume).
var _level := 0.0


func _ready() -> void:
	# keep playing while the tree is paused (the music belongs to the UI)
	process_mode = Node.PROCESS_MODE_ALWAYS
	for player: AudioStreamPlayer in [_music, _ambience]:
		_full_volume_db[player] = player.volume_db
		# a file imported without loop still repeats
		player.finished.connect(player.play)
	_apply_level(0.0)


## Fade the music and ambience in for a day's planning. The day's song
## (boss_song on a boss day, planning_song otherwise) starts from the top if it
## isn't the one already loaded; otherwise it carries on where it paused.
## Ignored while Sfx.is_muted (the Debug jump's passed-over days), the same as
## every sound effect, so only the day the jump lands on starts its song.
## is_boss_day: whether today has a major (boss) quest (HallRules.is_boss_day).
func start_planning(is_boss_day: bool) -> void:
	if Sfx.is_muted:
		return
	var song := boss_song if is_boss_day else planning_song
	if _music.stream != song:
		_music.stream = song
		_music.stop()
	for player: AudioStreamPlayer in [_music, _ambience]:
		if player.stream == null:
			continue
		if not player.playing:
			player.play()
		player.stream_paused = false
	_fade_to(1.0, fade_in_seconds)


## Fade the music and ambience out (the night falls, or the run is over). Not
## held back by Sfx.is_muted: a guild that falls on a muted day still goes quiet.
## They pause once silent, so the next start_planning picks up where they left off.
func stop_planning() -> void:
	_fade_to(0.0, fade_out_seconds)


## Tween _level to `target` over `seconds`, pausing both players at silence.
func _fade_to(target: float, seconds: float) -> void:
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_method(_apply_level, _level, target, seconds)
	if target <= 0.0:
		_fade.tween_callback(func() -> void:
			_music.stream_paused = true
			_ambience.stream_paused = true)


## Set both players' loudness to `level` (0..1) of their full volume. The
## fade runs on a linear scale so it sounds even, not on decibels.
func _apply_level(level: float) -> void:
	_level = level
	for player: AudioStreamPlayer in [_music, _ambience]:
		player.volume_db = _full_volume_db[player] + linear_to_db(maxf(level, 0.0001))
