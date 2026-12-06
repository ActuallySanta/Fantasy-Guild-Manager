extends TestCase
## Test: the Music autoload fades the planning song and ambience in and out,
## and swaps to the boss song on a boss day.
## Scene: tools/tests/music_test.tscn


func _ready() -> void:
	# short fades so the test doesn't wait long
	Music.fade_in_seconds = 0.2
	Music.fade_out_seconds = 0.2
	check(Music.planning_song != null and Music.boss_song != null, "both songs set on music.tscn")
	check(Music._ambience.stream != null, "ambience set on music.tscn")

	Music.start_planning(false)
	check(Music._music.stream == Music.planning_song, "an ordinary day plays planning_song")
	check(Music._music.playing and Music._ambience.playing, "song and ambience playing")
	await get_tree().create_timer(0.4).timeout
	check_near(Music._level, 1.0, 0.001, "faded in to full volume")
	check_near(Music._music.volume_db, Music._full_volume_db[Music._music], 0.01, "song at its authored volume")

	Music.stop_planning()
	await get_tree().create_timer(0.4).timeout
	check_near(Music._level, 0.0, 0.001, "faded out to silence")
	check(Music._music.stream_paused and Music._ambience.stream_paused, "both paused once silent")

	Music.start_planning(true)
	check(Music._music.stream == Music.boss_song, "a boss day plays boss_song")
	check(not Music._music.stream_paused and not Music._ambience.stream_paused, "both resume")
	await get_tree().create_timer(0.4).timeout
	check_near(Music._level, 1.0, 0.001, "boss day faded in")

	# the Debug jump's mute (Sfx.is_muted) holds the music back like every sound
	Sfx.is_muted = true
	Music.start_planning(false)
	check(Music._music.stream == Music.boss_song, "a muted start_planning changes nothing")
	Music.stop_planning()
	Sfx.is_muted = false
	await get_tree().create_timer(0.4).timeout
	check_near(Music._level, 0.0, 0.001, "stop_planning still fades out while muted")
	Music.start_planning(false)
	check(Music._music.stream == Music.planning_song, "unmuted, the day's song starts again")

	# the songs and ambience are imported to loop
	check((Music.planning_song as AudioStreamOggVorbis).loop, "planning_song loops")
	check((Music.boss_song as AudioStreamOggVorbis).loop, "boss_song loops")
	check((Music._ambience.stream as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED, "ambience loops")
	finish()
