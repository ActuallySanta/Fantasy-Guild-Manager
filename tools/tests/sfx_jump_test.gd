extends TestCase
## The Debug tools' day skips don't pile sounds up: Jump to day plays only the
## dawn it lands on (the days passed on the way run with Sfx.is_muted), two
## quick Skip day taps leave one dawn playing, and a guild that falls on a
## muted day still gets its Game Over sound. Every sound gets a silent
## stream, so voices can be counted without real files.
## Scene: tools/tests/sfx_jump_test.tscn

## Length of the injected silent streams (seconds): long enough to still be
## playing when the voices are counted.
const SILENT_SECONDS := 3.0
## Sample rate of the injected streams (Hz).
const MIX_RATE := 22050
## Frames to wait for refreshes to settle.
const SETTLE_FRAMES := 5
## Day the Game Over check starts on, and the day it tries to jump to (no
## free recruits by then, so an empty, broke guild falls at the first dawn).
const FALL_START_DAY := 12
const FALL_TARGET_DAY := 20


func _ready() -> void:
	var saved_streams: Dictionary = Sfx._streams.duplicate()
	var silent := _silent_wav(SILENT_SECONDS)
	for sound_name in Sfx.SOUNDS:
		Sfx._streams[sound_name] = [silent]

	var hall := await _make_hall()
	_silence_all()
	HallDebug.jump_to_day(hall, HallMain.MILESTONE_DAY)
	check(GameState.day == HallMain.MILESTONE_DAY, "jump lands on day %d (got %d)" % [HallMain.MILESTONE_DAY, GameState.day])
	check(not Sfx.is_muted, "the mute is lifted after the jump")
	check(_voices_playing(&"day_start") == 0, "no skipped dawn plays day_start (got %d)" % _voices_playing(&"day_start"))
	check(_voices_playing(&"story_day") == 1, "the landing day's story_day plays once (got %d)" % _voices_playing(&"story_day"))
	check(_voices_playing() <= 2, "at most 2 sounds at once after a 9-day jump (got %d)" % _voices_playing())

	_silence_all()
	HallDebug.skip_day(hall)
	HallDebug.skip_day(hall)
	check(_voices_playing(&"day_start") == 1, "two quick skips leave one dawn playing (got %d)" % _voices_playing(&"day_start"))

	await _game_over_check(hall)

	# let the header's day flip (HallFx.flip waits a frame, then calls back
	# into the header) start before the hall goes, or it calls into a freed node
	await _settle()
	_silence_all()
	hall.queue_free()
	await get_tree().process_frame
	Sfx._streams = saved_streams
	finish()


## An empty, broke guild at the standing floor falls at the first dawn of a
## jump, which is a muted day: game_over must still sound once, and the jump stops.
func _game_over_check(hall: Node) -> void:
	GameState.day = FALL_START_DAY
	CharacterContainer.active_characters.clear()
	CharacterContainer.hireable_characters.clear()
	GuildUpgrades.gold = 0
	GuildUpgrades.standing = GuildUpgrades.MINIMUM_STANDING
	hall.run_over_stats = {}
	await _settle()
	_silence_all()
	HallDebug.jump_to_day(hall, FALL_TARGET_DAY)
	check(not hall.run_over_stats.is_empty(), "setup: the guild fell during the jump")
	check(GameState.day == FALL_START_DAY + 1, "the jump stops on the day the guild fell (got %d)" % GameState.day)
	check(_voices_playing(&"game_over") == 1, "game_over sounds once though its day was muted (got %d)" % _voices_playing(&"game_over"))
	check(not Sfx.is_muted, "the mute is lifted after a jump that stopped early")


## A fresh hall on day 1 with a small roster, tutorial and Welcome out of the way.
func _make_hall() -> Node:
	GameState.day = 1
	GuildUpgrades.reset()
	CharacterContainer.active_characters.clear()
	CharacterContainer.released_characters.clear()
	for hero_index in 3:
		CharacterContainer.active_characters.append(GuildCharacter.new())
	var hall: Node = load("uid://dtw7iu2s1gibm").instantiate()  # Scenes/hall_main.tscn
	add_child(hall)
	hall.is_welcome_open = false
	if hall.tutorial and hall.tutorial.is_running():
		hall.tutorial.skip_tutorial()
	await _settle()
	return hall


func _settle() -> void:
	for frame in SETTLE_FRAMES:
		await get_tree().process_frame


## Stop every voice and drop every waiting play_after, so each check counts
## only what the action under test played.
func _silence_all() -> void:
	Sfx.cancel_scheduled()
	for voice: AudioStreamPlayer in Sfx._voices:
		voice.stop()


## How many Sfx voices are playing `sound_name` right now (any sound when empty).
## @param sound_name: a key of Sfx.SOUNDS, or &"" for all.
## @return: the count.
func _voices_playing(sound_name: StringName = &"") -> int:
	var count := 0
	for voice_index in Sfx._voices.size():
		if Sfx._voices[voice_index].playing and (sound_name == &"" or Sfx._voice_sounds[voice_index] == sound_name):
			count += 1
	return count


## A silent 16-bit mono stream `seconds` long.
## @param seconds: length in seconds.
## @return: the stream.
func _silent_wav(seconds: float) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = false
	wav.mix_rate = MIX_RATE
	var bytes := PackedByteArray()
	bytes.resize(int(seconds * MIX_RATE) * 2)
	bytes.fill(0)
	wav.data = bytes
	return wav
