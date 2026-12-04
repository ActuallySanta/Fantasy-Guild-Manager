extends TestCase
## Window fit test: a wide (desktop) window gets the phone's 720x1280 canvas
## with aspect "keep" (black bars), and a narrow phone window gets the
## project's "expand" settings back.
## Scene: tools/tests/window_fit_test.tscn


func _ready() -> void:
	var window := get_window()
	var project_size := window.content_scale_size
	window.size = Vector2i(1600, 900)
	HallWindowFit.init(window)
	await get_tree().process_frame
	check(window.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP, "wide window keeps aspect (got %s, size %s)" % [window.content_scale_aspect, window.size])
	check(window.content_scale_size == HallWindowFit.PHONE_SIZE, "wide window uses the phone canvas")
	window.size = Vector2i(720, 1560)
	await get_tree().process_frame
	check(window.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_EXPAND, "narrow window expands again (size %s)" % window.size)
	check(window.content_scale_size == project_size, "narrow window gets the project canvas back")
	finish()
