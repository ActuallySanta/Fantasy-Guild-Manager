## Hall window fit: keeps the hall phone-shaped on wide screens.
##
## project.godot stretches the 720-wide canvas with aspect "expand", so a phone
## of any height fills its whole screen. On a desktop (a browser window or the
## native window, both landscape) "expand" would stretch the hall sideways
## instead. So while the window is wider than WIDE_ASPECT, the canvas is locked
## to the phone's 720x1280 with aspect "keep", and the rest of the window is
## left as black bars. Once the window is narrow again (a phone, a portrait
## tablet, a resized desktop window) the project's own settings come back.
##
## The state lives in static vars: it's display info, not run state, so it
## should survive start_new_run's scene reload (init() is safe to call again).
class_name HallWindowFit
extends RefCounted


# ============================================================ TUNING

## The phone canvas shown on wide screens, in design px (HallFontScale's design
## canvas: 9:16).
const PHONE_SIZE := Vector2i(720, 1280)
## Width / height ratio above which the window counts as wide and gets the
## phone shape. 0.75 is a portrait tablet (3:4): anything narrower keeps
## "expand", so phones with browser bars never get thin side bars.
const WIDE_ASPECT := 0.75


# ============================================================ STATE

## The project's own stretch settings, saved the first time, to restore when
## the window turns narrow again.
static var _project_aspect := Window.CONTENT_SCALE_ASPECT_EXPAND
static var _project_size := Vector2i.ZERO
## Whether the phone shape is applied right now.
static var _applied := false


# ============================================================ SETUP

## Fit `window` now, and again whenever it's resized.
## window = the root game window.
static func init(window: Window) -> void:
	if _project_size == Vector2i.ZERO:
		_project_aspect = window.content_scale_aspect
		_project_size = window.content_scale_size
	# the root window outlives scene reloads, so connect only once
	if not window.size_changed.is_connected(_on_size_changed):
		window.size_changed.connect(_on_size_changed)
	_fit(window)


## size_changed hook: re-fit the root window.
static func _on_size_changed() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		_fit(tree.root)


## Lock the canvas to PHONE_SIZE while `window` is wide, restore the project's
## stretch settings once it isn't.
static func _fit(window: Window) -> void:
	if window.size.y <= 0:
		return
	var wide := float(window.size.x) / float(window.size.y) > WIDE_ASPECT
	if wide:
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		window.content_scale_size = PHONE_SIZE
		_applied = true
	elif _applied:
		# only undo our own change, so a caller that set its own (the playtest
		# bridge's eyes mode) keeps it
		window.content_scale_aspect = _project_aspect
		window.content_scale_size = _project_size
		_applied = false
