extends TestCase
## Test: the Sound effects volume. Sfx plays on the SFX bus, set_volume turns
## that bus up and down (muting it at 0), and the Menu scene has the slider.
## Doesn't save anything: user://settings.cfg is shared with the real game.
## Scene: tools/tests/sfx_volume_test.tscn


func _ready() -> void:
	var bus_index := AudioServer.get_bus_index(Sfx.BUS)
	check(bus_index >= 0, "the SFX bus exists in default_bus_layout.tres")
	check(Sfx._voices.all(func(voice: AudioStreamPlayer) -> bool: return voice.bus == Sfx.BUS), "every voice plays on the SFX bus")
	check(AudioServer.get_bus_send(bus_index) == &"Master", "the SFX bus sends to Master")

	var saved_volume := Sfx.volume
	Sfx.set_volume(0.5)
	check_near(AudioServer.get_bus_volume_db(bus_index), linear_to_db(0.5), 0.01, "half volume is about -6 dB")
	check(not AudioServer.is_bus_mute(bus_index), "not muted at half")
	Sfx.set_volume(0.0)
	check(AudioServer.is_bus_mute(bus_index), "muted at 0")
	Sfx.set_volume(2.0)
	check_near(Sfx.volume, 1.0, 0.0001, "clamped to 1")
	check_near(AudioServer.get_bus_volume_db(bus_index), 0.0, 0.01, "full volume is 0 dB")
	check(not AudioServer.is_bus_mute(bus_index), "unmuted again")
	Sfx.set_volume(saved_volume)

	var menu: Control = load("res://Scenes/Overlays/Menu/overlay_menu.tscn").instantiate()
	var slider := menu.get_node_or_null("%SfxSlider") as HSlider
	check(slider != null, "the Menu has a Sound effects slider")
	if slider != null:
		check_near(slider.min_value, 0.0, 0.0001, "slider starts at 0")
		check_near(slider.max_value, 1.0, 0.0001, "slider ends at 1")
	check(menu.get_node_or_null("%SfxLabel") is Label, "the Menu has the volume label")
	menu.free()
	finish()
