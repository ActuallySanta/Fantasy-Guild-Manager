extends TestCase
## Pip's portrait (Scenes/Components/pip_portrait.tscn) flickers into Demon Pip
## only after flicker_after_seconds on one tutorial step: never before, only
## while on screen, always ending back on Pip in Pip's framing, and
## reset_idle() (a new step) starts the minute again. The rolls are made
## certain (flicker_chance 1) and time is fed straight into _process.
## Scene: tools/tests/pip_flicker_test.tscn

const PIP_PORTRAIT_SCENE := preload("uid://blh0qtbqrv2gm")  # Scenes/Components/pip_portrait.tscn

var _portrait: PipPortrait
var _art: TextureRect


func _ready() -> void:
	_portrait = PIP_PORTRAIT_SCENE.instantiate()
	var holder := Control.new()
	holder.size = Vector2(84, 84)
	add_child(holder)
	holder.add_child(_portrait)
	_portrait.size = Vector2(84, 84)
	# the test drives time itself
	_portrait.set_process(false)
	_portrait.flicker_chance = 1.0
	_art = _portrait.get_node("%Art")
	await get_tree().process_frame

	_check_pip("starts as Pip")
	_portrait._process(_portrait.flicker_after_seconds - 1.0)
	_check_pip("no flicker before the minute")

	# hidden time doesn't count
	_portrait.visible = false
	_portrait._process(10.0)
	_portrait.visible = true
	_portrait._process(0.5)
	_check_pip("time off screen doesn't count")

	_portrait._process(1.0)
	_check_demon("flickers to Demon Pip once the minute is up")
	# run the flicker out: 2 * flashes - 1 swaps, each flash_seconds apart
	var swaps := _portrait.flashes * 2 - 1
	var demon_shows := 1
	for i in swaps:
		_portrait._process(_portrait.flash_seconds + 0.001)
		if _art.texture == _portrait.demon_art:
			demon_shows += 1
	check(demon_shows == _portrait.flashes, "Demon Pip shows `flashes` times (%d)" % demon_shows)
	_check_pip("a flicker ends back on Pip")

	# a new step mid-flicker puts Pip back and restarts the minute
	_portrait._process(_portrait.roll_every_seconds + 0.01)
	_check_demon("rolls again after roll_every_seconds")
	_portrait.reset_idle()
	_check_pip("reset_idle shows Pip")
	_portrait._process(_portrait.flicker_after_seconds - 1.0)
	_check_pip("reset_idle restarts the minute")

	# no rolls at all with flicker_chance 0
	_portrait.reset_idle()
	_portrait.flicker_chance = 0.0
	for i in 30:
		_portrait._process(5.0)
	_check_pip("never flickers at flicker_chance 0")
	finish()


## Pip's art in Pip's framing.
func _check_pip(message: String) -> void:
	check(_art.texture == _portrait.art, message + ": Pip's art")
	check_near(_art.anchor_left, _portrait.art_anchors.x, 0.001, message + ": Pip's framing")


## Demon Pip's art in its framing.
func _check_demon(message: String) -> void:
	check(_art.texture == _portrait.demon_art, message + ": Demon Pip's art")
	check_near(_art.anchor_left, _portrait.demon_art_anchors.x, 0.001, message + ": Demon Pip's framing")
