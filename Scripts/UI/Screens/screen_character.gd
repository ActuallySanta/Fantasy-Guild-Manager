## Character details: portrait, health, today's task, all five stats with the
## Armory, gear and Pluck bonuses shown, gear slots, and the full backstory.
## Recruits get a Hire button.
## Guild members (living or fallen) get a Release button. It opens a confirm
## sheet over the screen that says what releasing costs before anything happens.
## Gear: one row per equipped item (Take off) and per empty slot (Equip). Equip
## opens a pick list of owned items this hero's role can use; items worn by
## another hero can be taken from them. Rules live in the ItemShop autoload.
## Scene: Scenes/Screens/screen_character.tscn
extends VBoxContainer

const GearRowScene := preload("uid://5qr0450k1huj")  # Scenes/Rows/Items/gear_row.tscn

# ---- MOTION
## Ink a stat line's number flashes when it changes (gear, training), and how
## big the line grows.
const STAT_CHANGE_INK := Color("#2F7A3A")
const STAT_CHANGE_POP := 1.06

# ---- SIMPLIFIED (Info-Chunking): set to true to restore
## "No injuries yet" beside the health chip ("2 injuries taken" still shows).
const SHOW_NO_INJURIES := false
## The note under the stats explaining how Pluck grows (TEXT_PLUCK_NOTE).
const SHOW_PLUCK_NOTE := false
## "Knight gear only" under each empty gear slot.
const SHOW_SLOT_HINT := false

# ---- TEXT
const TEXT_ROLE := "the %s"
const TEXT_INJURIES := "%s taken"
const TEXT_NO_INJURIES := "No injuries yet"
const TEXT_ARMORY_BONUS := " (+%d Armory)"
const TEXT_LIBRARY_BONUS := " (+%d Library)"
const TEXT_GEAR_BONUS := " (+%d gear)"
const TEXT_PLUCK_BONUS := " (+%d Pluck)"
const TEXT_EMPTY_SLOT := "Empty slot"
const TEXT_EMPTY_HINT := "%s gear only"
## Gear note: only shown when there's something to explain (nothing fits, or
## the hero has fallen). The rows themselves say the rest.
const TEXT_PICK_NONE := "No %s gear yet. Try the Shop."
const TEXT_GEAR_DEAD := "%s can't use gear anymore."
const TEXT_WORN_BY := " · on %s"
const BUTTON_EQUIP := "Equip"
const BUTTON_TAKE := "Take"
const BUTTON_TAKE_OFF := "Take off"
const BUTTON_CANCEL := "Cancel"
## The numbers follow HallRules.PLUCK_GAIN_BY_ODDS and GuildCharacter's Pluck bonus.
const TEXT_PLUCK_NOTE := "Wins raise Pluck: +1 at Strong odds, up to +4 on a Long shot. Each level adds 10% to the other stats (at least +1)."
const TEXT_RECRUIT := "Recruit"
const TEXT_RETURNING := "Former member"
const TEXT_FREE := "Free today"
const TEXT_DIED_ON := "Died on Day %d · %s"
const TEXT_FALLEN := "Fallen"
const TEXT_ON_QUEST := "#%d %s (%s)"
const TEXT_TRAINING := "Training %s tonight (+%d)"
const TEXT_IN_BED := "In a Hospital bed · healthy in %s"
const BUTTON_BACK := "Back"
const BUTTON_HIRE := "Hire · free"
const BUTTON_HIRE_COST := "Hire · %dg"
const BUTTON_RELEASE := "Release"
# Release confirm sheet
const TEXT_RELEASE_TITLE := "Release %s?"
const TEXT_RELEASE_COST := "Gone for good. Gear returns to your inventory. Costs %d standing."
const TEXT_RELEASE_FALLEN := "Their gear returns to your inventory."
const TEXT_RELEASE_QUEST := " They'll leave %s."
const BUTTON_RELEASE_CONFIRM := "Release"

# ---- NODES
# Identity
@onready var _scroll: ScrollContainer = %Scroll
@onready var _portrait = %Portrait            # portrait.gd
@onready var _name: Label = %Name
@onready var _role: Label = %Role
# Health and task
@onready var _health_chip = %HealthChip       # chip.gd
@onready var _injuries: Label = %Injuries
@onready var _task: Label = %Task
# Stats and story
@onready var _stat_lines: VBoxContainer = %StatLines
@onready var _pluck_note: Label = %PluckNote
@onready var _backstory: Label = %Story
# Gear
@onready var _gear_heading: Label = %GearHeading
@onready var _gear_lines: VBoxContainer = %GearLines
@onready var _gear_note: Label = %GearNote
# Footer
@onready var _back_button: Button = %BackButton
@onready var _hire_button: Button = %HireButton
@onready var _release_button: Button = %ReleaseButton
# Release confirm sheet (top_level in the scene, so the VBox doesn't lay it out
# and it covers the whole hall like the other overlays)
@onready var _release_confirm: Control = %ReleaseConfirm
@onready var _release_dim: Control = %ReleaseDim
@onready var _release_title: Label = %ReleaseTitle
@onready var _release_sub: Label = %ReleaseSub
@onready var _release_cancel_button: Button = %ReleaseCancelButton
@onready var _release_confirm_button: Button = %ReleaseConfirmButton

## The main hall script (state + actions), set in setup().
var hall: HallMain
## The Equip pick list is open (view state; closes when another hero is shown).
var _is_picking_gear := false
var _gear_character: GuildCharacter
## Whose stats are drawn, and each stat line's text, to pop the lines that
## change while the same hero is showing (null = not drawn yet).
var _stats_character: GuildCharacter
var _shown_stat_texts := {}
## The Release confirm sheet is open (view state; closes when another hero is shown).
var _is_confirming_release := false
var _release_character: GuildCharacter


func setup(main: HallMain) -> void:
	hall = main
	_back_button.pressed.connect(hall.close_screen)
	_hire_button.pressed.connect(_on_hire_pressed)
	_release_button.pressed.connect(_on_release_pressed)
	_release_cancel_button.pressed.connect(_on_release_cancelled)
	_release_confirm_button.pressed.connect(_on_release_confirmed)
	_release_dim.gui_input.connect(_on_release_dim_input)
	_back_button.text = BUTTON_BACK
	_hire_button.text = BUTTON_HIRE
	_release_button.text = BUTTON_RELEASE
	_release_cancel_button.text = BUTTON_CANCEL
	_release_confirm_button.text = BUTTON_RELEASE_CONFIRM
	_pluck_note.text = TEXT_PLUCK_NOTE
	_pluck_note.visible = SHOW_PLUCK_NOTE
	HallStyle.style_button(_back_button, "wood")
	HallStyle.style_button(_hire_button, "gold")
	HallStyle.style_button(_release_button, "wood")
	HallStyle.style_button(_release_cancel_button, "paper")
	HallStyle.style_button(_release_confirm_button, "wood")


func scroll_to_top() -> void:
	_scroll.scroll_vertical = 0


func refresh() -> void:
	var character := _shown_character()
	var is_recruit := CharacterContainer.hireable_characters.has(character)

	_portrait.show_character(character)
	_name.text = character.name
	_role.text = TEXT_ROLE % HallStyle.role_name(character)
	_health_chip.set_health(character)
	if character.injury_count > 0:
		_injuries.text = TEXT_INJURIES % HallStyle.count_text(character.injury_count, "injury", "injuries")
	else:
		_injuries.text = TEXT_NO_INJURIES
	_injuries.visible = character.injury_count > 0 or SHOW_NO_INJURIES
	_show_task(character, is_recruit)
	_show_stats(character)
	_show_gear(character, is_recruit)
	_backstory.text = HallStyle.clean_backstory(character)

	_hire_button.visible = is_recruit
	_hire_button.disabled = hall.is_roster_full()
	if CharacterContainer.hire_price(character) > 0:
		_hire_button.text = BUTTON_HIRE_COST % CharacterContainer.hire_price(character)
	else:
		_hire_button.text = BUTTON_HIRE
	_release_button.visible = not is_recruit
	_show_release_confirm(character, is_recruit)


## The character this screen is showing (set by hall.open_character).
func _shown_character() -> GuildCharacter:
	return hall.active_screen.character


## "Recruit", "Former member", "Free today", or "#2 Escort the Merchant (sent)".
func _show_task(character: GuildCharacter, is_recruit: bool) -> void:
	if is_recruit and CharacterContainer.released_characters.has(character):
		_task.text = TEXT_RETURNING
		return
	if is_recruit:
		_task.text = TEXT_RECRUIT
		return
	if HallStyle.is_dead(character):
		if character.died_on_day >= 0:
			_task.text = TEXT_DIED_ON % [character.died_on_day, character.died_on_quest]
		else:
			_task.text = TEXT_FALLEN
		return
	var quest_index := hall.quest_index_of(character)
	if quest_index < 0 and GuildUpgrades.is_patient(character):
		var nights := GuildUpgrades.get_nights_until_healthy(character, true)
		_task.text = TEXT_IN_BED % HallStyle.count_text(nights, "night", "nights")
		return
	if quest_index < 0 and GuildUpgrades.is_training(character):
		var stat_name: String = HallStyle.STATS[GuildUpgrades.get_training_stat(character)].name
		_task.text = TEXT_TRAINING % [stat_name, GuildUpgrades.get_training_gain()]
		return
	if quest_index < 0:
		_task.text = TEXT_FREE
		return
	var entry: Dictionary = hall.quest_entries[quest_index]
	var party_state := "sent" if entry.state == HallStyle.QUEST_STATE_SENT else "picked"
	_task.text = TEXT_ON_QUEST % [quest_index + 1, entry.quest.questTitle, party_state]


## One line per stat: name and base value, then the Armory, gear and Pluck bonuses
## as separate tags ("5 (+1 Armory) (+2 gear)"), in that stat's ink inside an
## outline inked the same colour.
## The StatLines node has one authored line per stat, each with Row/Name and Row/Value.
func _show_stats(character: GuildCharacter) -> void:
	var is_same_hero := character == _stats_character
	_stats_character = character
	for stat_index in HallStyle.STAT_COUNT:
		var stat: Dictionary = HallStyle.STATS[stat_index]
		var line: PanelContainer = _stat_lines.get_child(stat_index)
		var name_label: Label = line.get_node("Row/Name")
		var value_label: Label = line.get_node("Row/Value")

		# the Armory only boosts the quest stats, not Pluck
		var armory_bonus := 0
		if stat_index < HallStyle.QUEST_STAT_COUNT:
			armory_bonus = GuildUpgrades.get_stat_bonus(character, stat_index)

		var gear_bonus := 0
		if stat_index < HallStyle.QUEST_STAT_COUNT:
			gear_bonus = ItemShop.get_item_bonus(character, stat_index)

		# Pluck raises the quest stats (not itself); the amount comes from the character
		var pluck_bonus := 0
		if stat_index < HallStyle.QUEST_STAT_COUNT:
			pluck_bonus = character.get_pluck_stat_bonus(stat_index)

		# the number is the stat before any bonus, like the stat chips; quests use the sum
		name_label.text = stat.name
		value_label.text = str(HallStyle.quest_stat_value(character, stat_index) - HallStyle.stat_bonus(character, stat_index))
		if armory_bonus > 0:
			# Power / Defense come from the Armory, Wisdom / Sleaziness from the Library
			var is_library_stat := stat_index == GuildCharacter.StatType.WISDOM or stat_index == GuildCharacter.StatType.SLEAZINESS
			value_label.text += (TEXT_LIBRARY_BONUS if is_library_stat else TEXT_ARMORY_BONUS) % armory_bonus
		if gear_bonus > 0:
			value_label.text += TEXT_GEAR_BONUS % gear_bonus
		if pluck_bonus > 0:
			value_label.text += TEXT_PLUCK_BONUS % pluck_bonus
		HallStyle.set_font_color(name_label, stat.color)
		HallStyle.set_font_color(value_label, stat.color)
		# the stat's ink on its paper tint, like the Training Yard's stat buttons
		HallStyle.fill_art(line, HallStyle.INK_BOX_STYLE, stat.bg, stat.color)

		# a number that changed for the same hero (gear on / off) pops and flashes
		if is_same_hero and _shown_stat_texts.get(stat_index, value_label.text) != value_label.text:
			HallFx.pop(line, STAT_CHANGE_POP)
			HallFx.flash_text(value_label, STAT_CHANGE_INK)
		_shown_stat_texts[stat_index] = value_label.text


## Worn items, empty slots, and (while picking) the owned items that fit.
func _show_gear(character: GuildCharacter, is_recruit: bool) -> void:
	_gear_heading.visible = not is_recruit
	_gear_lines.visible = not is_recruit
	_gear_note.visible = not is_recruit
	if character != _gear_character:
		_gear_character = character
		_is_picking_gear = false
	HallStyle.clear_children(_gear_lines)
	if is_recruit:
		return

	var is_dead := HallStyle.is_dead(character)
	var role_name := HallStyle.role_name(character)
	if is_dead:
		_is_picking_gear = false

	for item in character.equipped_items:
		var worn_row: Control = HallStyle.add_row(_gear_lines, GearRowScene)
		worn_row.setup(HallStyle.item_look(item), BUTTON_TAKE_OFF, "paper", hall.unequip_item.bind(item))
		# just equipped: it slams into the slot
		if hall.pending_fx.get("gear_in") == item:
			HallFx.stamp_in(worn_row, 1.25)

	var free_slots := maxi(character.max_items - character.equipped_items.size(), 0)
	for slot in free_slots:
		var button_text := ""
		if not is_dead and slot == 0:
			button_text = BUTTON_CANCEL if _is_picking_gear else BUTTON_EQUIP
		var empty_row: Control = HallStyle.add_row(_gear_lines, GearRowScene)
		var slot_hint := TEXT_EMPTY_HINT % role_name if SHOW_SLOT_HINT else ""
		empty_row.setup_empty(TEXT_EMPTY_SLOT, slot_hint, button_text,
				"paper" if _is_picking_gear else "blue", _toggle_gear_picker)
		# just taken off: the freed slot fades back in
		if slot == 0 and hall.pending_fx.get("gear_out", false):
			HallFx.fade_in(empty_row)
	if free_slots == 0:
		_is_picking_gear = false

	var choices: Array[StandardItem] = []
	if _is_picking_gear:
		choices = ItemShop.items_for(character)
	for item in choices:
		var look := HallStyle.item_look(item)
		var button_text := BUTTON_EQUIP
		if item.curr_user != null:
			look.effect += TEXT_WORN_BY % item.curr_user.name
			button_text = BUTTON_TAKE
		HallStyle.add_row(_gear_lines, GearRowScene).setup(
			look, button_text, "green", _on_gear_picked.bind(item), true)

	_gear_note.visible = is_dead or (_is_picking_gear and choices.is_empty())
	if is_dead:
		_gear_note.text = TEXT_GEAR_DEAD % character.name
	else:
		_gear_note.text = TEXT_PICK_NONE % role_name


func _toggle_gear_picker() -> void:
	_is_picking_gear = not _is_picking_gear
	hall.queue_refresh()


func _on_gear_picked(item: StandardItem) -> void:
	_is_picking_gear = false
	hall.equip_item(item, _shown_character())


func _on_hire_pressed() -> void:
	hall.hire(_shown_character())
	hall.close_screen()


## The Release confirm sheet: "Release Mira?" plus what it costs and, if they're
## in a party, which quest they'll leave. Hidden for recruits and when not open.
func _show_release_confirm(character: GuildCharacter, is_recruit: bool) -> void:
	# a different hero (or a recruit) never opens with the sheet already up
	if character != _release_character or is_recruit:
		_release_character = character
		_is_confirming_release = false
	_release_confirm.visible = _is_confirming_release
	if not _is_confirming_release:
		return

	_release_title.text = TEXT_RELEASE_TITLE % character.name
	var standing_cost := hall.release_standing_cost(character)
	if standing_cost > 0:
		_release_sub.text = TEXT_RELEASE_COST % standing_cost
	else:
		_release_sub.text = TEXT_RELEASE_FALLEN
	var quest_index := hall.quest_index_of(character)
	if quest_index >= 0:
		_release_sub.text += TEXT_RELEASE_QUEST % hall.quest_entries[quest_index].quest.questTitle


## Footer Release button: open the confirm sheet (nothing happens yet).
func _on_release_pressed() -> void:
	_is_confirming_release = true
	hall.queue_refresh()


func _on_release_cancelled() -> void:
	_is_confirming_release = false
	hall.queue_refresh()


## Confirmed: the hall does the releasing, then the screen goes back to where it
## was opened from (this hero isn't in the guild anymore).
func _on_release_confirmed() -> void:
	_is_confirming_release = false
	hall.release(_shown_character())
	hall.close_screen()


## Tapping the dimmed background cancels, like the End Day sheet.
func _on_release_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_on_release_cancelled()
