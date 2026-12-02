## Pip's portrait on the tutorial bubble: Pip's art clipped to the round
## portrait mask (parchment ground) under the round frame, the same mask and
## frame as the heroes' round portraits. Tap it to move Pip or open the chip
## (OverlayTutorial connects gui_input).
##
## Once the player has sat on one tutorial step for about a minute
## (flicker_after_seconds), every roll_every_seconds there's a flicker_chance
## that Pip flickers into Demon Pip for a moment. OverlayTutorial calls
## reset_idle() whenever the step changes.
##
## All the art, framing and flicker numbers are exported and set in the scene.
## Scene: Scenes/Components/pip_portrait.tscn
class_name PipPortrait
extends Control


## Pip's own art.
@export var art: Texture2D
## Where `art` sits on the round mask, as anchors (x = left, y = top,
## z = right, w = bottom; 0 and 1 are the mask's edges). The art keeps its
## aspect, centred in that box. Pip.png is a 781 x 781 canvas Pip fills edge to
## edge; a box 0.7 of the mask wide fits the whole sprite (its farthest pixel is
## ~453 px from its centre) inside the frame ring's inner edge (~0.83 of the
## mask's radius), nudged right and up because Pip sits a little left of and
## below the canvas centre.
@export var art_anchors := Vector4(0.16, 0.14, 0.86, 0.84)
## The art Pip flickers into.
@export var demon_art: Texture2D
## The same framing for `demon_art`: the whole sprite inside the frame ring.
## Demon Pip.png is a 2160 x 1620 canvas with its farthest pixel ~691 px from
## the canvas centre, so its box is 1.27 of the mask wide (centred), which
## shows Demon Pip at about Pip's size.
@export var demon_art_anchors := Vector4(-0.135, -0.135, 1.135, 1.135)

@export_group("Flicker")
## Seconds on the same tutorial step (while the portrait is on screen) before
## Pip may start flickering.
@export var flicker_after_seconds := 60.0
## Seconds between flicker rolls once flicker_after_seconds has passed.
@export var roll_every_seconds := 4.0
## Chance (0..1) that a roll flickers.
@export_range(0.0, 1.0) var flicker_chance := 0.25
## How many times Demon Pip shows during one flicker.
@export var flashes := 2
## Seconds each swap (Demon Pip, then Pip again) holds during a flicker.
@export var flash_seconds := 0.07

## Seconds the portrait has been on screen since the last reset_idle().
var _idle_time := 0.0
## Seconds until the next flicker roll.
var _roll_timer := 0.0
## Art swaps still to come in the current flicker (0 = not flickering).
var _swaps_left := 0
## Seconds until the next swap in the current flicker.
var _swap_timer := 0.0
## Demon Pip is showing.
var _is_demon := false

# ---- NODES
@onready var _mask: TextureRect = %Mask
@onready var _art: TextureRect = %Art


func _ready() -> void:
	# the art is clipped by the portrait mask shader, not clip_children (broken
	# on iPhone Safari); keep the clip rect in step with the art's box
	_art.resized.connect(_update_mask)
	_show_art(false)


func _process(delta: float) -> void:
	if _swaps_left > 0:
		_swap_timer -= delta
		if _swap_timer <= 0.0:
			_swap()
		return
	# only time the player could actually see counts
	if not is_visible_in_tree():
		return
	_idle_time += delta
	if _idle_time < flicker_after_seconds:
		return
	_roll_timer -= delta
	if _roll_timer > 0.0:
		return
	_roll_timer = roll_every_seconds
	if randf() < flicker_chance:
		_start_flicker()


## The tutorial moved to a new step: start the minute again and show Pip.
func reset_idle() -> void:
	_idle_time = 0.0
	_roll_timer = 0.0
	_swaps_left = 0
	if _is_demon:
		_show_art(false)


## Begin a flicker: show Demon Pip, then swap back and forth `flashes` times,
## always ending on Pip.
func _start_flicker() -> void:
	if demon_art == null or flashes <= 0:
		return
	# Demon Pip `flashes` times means 2 * flashes shows in all; this is the first
	_swaps_left = flashes * 2 - 1
	_swap_timer = flash_seconds
	_show_art(true)


## One swap in a flicker (an odd number of them ends back on Pip).
func _swap() -> void:
	_swaps_left -= 1
	_swap_timer = flash_seconds
	_show_art(not _is_demon)


## Show Demon Pip (`demon` true) or Pip, each in its own framing.
## demon: which art to show.
func _show_art(demon: bool) -> void:
	_is_demon = demon
	_art.texture = demon_art if demon else art
	var anchors: Vector4 = demon_art_anchors if demon else art_anchors
	_art.set_anchor(SIDE_LEFT, anchors.x)
	_art.set_anchor(SIDE_TOP, anchors.y)
	_art.set_anchor(SIDE_RIGHT, anchors.z)
	_art.set_anchor(SIDE_BOTTOM, anchors.w)
	_update_mask()


## Point the art's mask shader at the mask's rect, in the art's own pixels.
func _update_mask() -> void:
	HallStyle.mask_to(_art, _mask.texture, Rect2(-_art.position, _mask.size))
