# Mobile Hall UI (playtest variant)

A phone-first UI for the guild game, built from the playtest feedback on the Deck,
Flow and Ledger prototypes. It keeps Flow's structure (one clear next step, stats visible
while picking a party), adds Ledger's navigation aids (tab badges, a home summary), and
changes the things all three were criticized for.
It is **UI only**: it runs on the existing systems (`CharacterContainer`, `GuildCharacter`,
`CreatedQuest`, `GameState`, `GuildUpgrades`, `QuestScoring`) and changes none of them.

- **Run it:** open `Scenes/hall_main.tscn` and press *Run Current Scene* (F6). It is also the project's main scene, so F5 runs it too.

## Look

A guild hall at night: dark wood behind everything, parchment cards, blackletter titles
(Pirata One) over an old-style serif (Alegreya). Quests are scrolls, applicants are letters
of introduction, buildings are plans on grid paper, and the night's results come back as
letters with a Success / Failed stamp.
Colour still carries meaning, now as ink: each stat has its own ink, green = good / sent,
red = bad / denied / hurt, blue = odds / to do, gold = money, and each quest type has a
coloured seal with its own icon (DUN, ESC, SCT, INT, BOSS: an exclamation point, FINAL: a
horned skull).

All art is a swappable placeholder. **See `Sprites/README.md`** for every file, what it's used
for and how to replace it. In short: images are in `Sprites/` and fonts in `Fonts/`, each surface is a
StyleBox in `Themes/Styles/`, and `Themes/hall_theme.tres` holds the named looks scenes use
(`theme_type_variation` = `TitleLabel`, `PaperCard`, `GoldButton`...). Scripts never build
boxes in code; they only pick a look or tint white art with an ink colour.

## What changed, by feedback

| Feedback | What Mobile Hall does |
|---|---|
| Can't compare one quest against all the others (Deck, Flow) | **Quests** tab (the Board) lists every quest of the day on one screen, with reward, party size, favored stat, state and odds |
| Can't see stats while assigning (Deck) | **Assign Party** picker shows each adventurer's health and four quest stats (favored one outlined), plus how much they add to the odds |
| Picked parties are dropped unless you send them (Flow) | Pinning anyone to a quest **sends** it; there's no separate Send step. The party stays until you unpin them, **Recall** (unpins everyone) or move them. Switching quests keeps every party |
| Hard to switch between quests (Ledger) | Numbered **quest strip** at the top of Assign Party. One tap switches quests, and each tab is coloured by state |
| Not sure what to do next (Ledger) | The nav badges point at what still needs doing, and an **End Day** button sits under the quest list (it opens the next undecided quest first if any are left) |
| Upgrades forgotten in every version | **Upgrades** tab badge when you can afford something, and the **End Day check** offers affordable upgrades before the day ends. None of these offer upgrades while the Guild tab is still locked (until Day 10, `GuildUpgrades.UNLOCK_DAY`, the Bone Drake's day, tutorial or not; Pip walks through it that day) |
| No way to get denied quests back (Ledger) | Denied quests stay on the Board. Open one and tap **Reconsider** |
| No signal when new recruits arrive (Ledger) | **Guild** badge ("3 new") each morning until you open Applicants |
| Hiring and questing blurred together (Deck) | Guild tab has two clearly separate folder tabs: **Your Guild** / **Applicants** |
| Tutorial skipped Home (Ledger) | Welcome card walks through Quests, Members, Guild and End Day, then lands on the Quests tab |
| Small buttons (Flow) | Main buttons are 88–96 px tall, nav tabs 100 px, list rows are tappable as a whole |
| Too much scrolling / decorative art (Ledger) | No decorative art. The Board fits 5 quests without much scrolling. "Coming soon" buildings collapse into one line |
| Quest results are walls of text (Flow) | **Day Report** is one short letter per quest: a result stamp, who went and at what odds, who got hurt, one line per story beat with an icon, and a one-line sign-off |

## Layout

```
┌ header ─ Day · next-boss countdown (BOSS seal, or FINAL before day 50, plus days left; hidden after day 50) · gold · standing · menu ┐
│ warning strip ─ "Last hero standing" (only when one death from falling) │
│ content ─ Board | Guild | Upgrades | Items  (or a screen over them) │
└ nav ─ Quests (undecided) · Members (new recruits) · Guild (affordable) · Items ┘
```

| Screen | What's on it |
|---|---|
| Board (tab, "Quests" in the nav) | All quests, then the **End Day** button. Rows show *Pick a party*, *Sent* or *Denied* with odds and mini portraits |
| Assign Party | Quest strip; quest card; party seats (filled ones stack beside the odds, empty ones share one row under them across the card; tap a filled one to remove them, an empty one to scroll down to the picker) with live odds; picker sorted best fit first, in three groups: free adventurers, then those already in another quest's party (greyed out, saying "Picked for / Sent on #N"; tapping one opens a Move popup that asks before taking them off that quest), then those who can't go (hospital bed, training) at the very bottom. Pinning anyone sends the quest (SENT is stamped on it); a saved run from before this rule sends any quest with a party on load. Footer: Deny / Back to Quests (open; the day-50 final has no Deny, since `HallRules.can_deny` refuses it: a denied final would leave the run with no ending, and the AI bridge rejects it too), Recall / Back to Quests (sent; Recall unpins everyone), or Quests / Reconsider (denied) |
| Guild (tab, "Members" in the nav) | A folder with two tabs: Your Guild (roster with health, two strongest stats and a status on the right: On quest #N, Idle, Training <stat>, In hospital or Fallen) / Applicants (a stack of letters of introduction; tap one peeking out to read it, Hire on the top one, with the applicant's whole backstory under the Hire button; applicants have no Details page). Bed count links to the Barracks |
| Upgrades (tab, "Guild" in the nav) | A folder with two tabs. **Facilities**: the Training Yard plan (heroes in a slot with a Pow / Def / Wis / Slz picker and Remove; "+ Add a hero" opens who can train, with Add or Move here) and the Hospital plan (heroes in a bed with nights left and Discharge; hurt heroes with nights at home vs in a bed and Admit; fallen heroes, Revive at level 5). Badge = hurt heroes not in a bed. **Build**: the treasury ledger, a plan per building (affordable first) with level diamonds, now/next effect, cost or what's missing, and "coming soon" buildings as rolled-up scrolls. Badge = upgrades you can afford |
| Items (tab, id "shop") | Locked until Day 5 (`ItemShop.UNLOCK_DAY`) in every run, tutorial or not. A folder with two tabs; the first visit each day opens on the Shop. **Inventory** (the "pack" section in code): every item the guild owns as goods tags (grouped by role), with a Hide equipped box and role filters. A worn item has its hero's round portrait on the corner and an "ON GWEN" ribbon; the item bar shows Take off (asks first, with the stat it drops) or Equip on… (a sheet of heroes of the right role: Equip, or Swap… for full slots, which asks which item comes off). **Shop**: today's goods as price tags (3 x 2, sold-out ones stamped); a torn-paper Buy bar just above the nav |
| Character | Portrait, health, injuries, today's task, five stats with Armory bonus, backstory, Hire for recruits |
| End Day check | Parties going out with odds, denied quests, affordable upgrades with buy buttons |
| Day Report | Totals (succeeded, gold, injuries), an "At home" line (training, healing), one letter per quest with its story. Everyday letters start folded with a down caret and "Tap to read the letter"; tapping opens the story and flips the caret up. Story quests never fold. While letters run below the bottom of the screen, a gold arrow bobs and flashes there until you scroll down (it holds still with Reduce motion). On Day 1 Pip walks through it: the totals, then opening a letter (that step waits until one is opened), then its story lines |
| Intro crawl | A new run only, before the tutorial. The story of how you inherited the guild rolls up a black screen, then **Open the Doors** (see "Intro crawl") |
| Quest travel | Every night, right after End Day (regular nights, boss nights and the final battle). A dark screen (the intro crawl's black, `HallStyle.INTRO_BG`, for now) reading "Going on a quest" with cycling dots, an empty backdrop and walker slot for drop-in art (`%Backdrop`, `%Walker`'s SpriteFrames), and the `quest_travel` ambience. After a random 2 to 4 s (`TRAVEL_MIN_SECONDS` / `TRAVEL_MAX_SECONDS` in `overlay_quest_travel.gd`) **View quest report** fades in; taps before it do nothing. Pressing it stops the sound and runs the dusk curtain into the Day Report, boss crawl or credits (`HallMain.close_quest_travel`). The night is rolled and saved before it shows, so closing the game here reopens on the result. Reduce motion keeps the screen and the wait but drops the bob, the dots and the fade. Pip's walkthrough stands aside while it shows (no dim, no button locks) and picks up on the Day Report. The rules playtest bridge and the night tests set `HallMain.skip_quest_travel` to go straight to the curtain |
| Boss crawl | Days 10, 20, 30 and 40 (every boss day but the final), after End Day and before that night's Day Report. The same text crawl as the credits (`CrawlSections` and `CrawlRoll`, shared with them), without the ledger, records, roll call or team credits: the day, then each boss fight in board order with its quest title, the story line by line, the party (skull or "survived") and "Victory!" or "Defeated...". Each fight takes its own ink (warm for a win, cold for a loss); the backdrop and roll speed are the victory ones only if every fight was won. **Continue** (`HallMain.close_boss_crawl`) opens the Day Report. It is presentation only: `shown_boss_crawl` is never saved, and `night_save` keeps the report as already showing, so closing the game mid-crawl reopens straight on the Day Report |
| Final Battle credits | Day 50 only. **Victory**: on a warm, dark backdrop the night's story rolls up the screen line by line, then who fought, a parchment ledger (final stats without the Bone Drake, run records, roll call), the team credits, and **Begin Freeplay**. **Defeat**: the same roll in cold colours with an epitaph, and **Found a New Guild** |
| Game Over | The guild ledger: days survived, a 2 x 3 grid (gold earned, quests won, heroes hired, fallen, final standing, Bone Drake), a roll call of every hero and their fate, and Found a New Guild |
| Menu | How to play, last night's report, Accessibility, a Volume slider for sounds and music (0-100%, sets the `Master` audio bus through `Sfx.set_volume`, saved to `user://settings.cfg`), reset upgrades (debug), abandon run |
| Accessibility | Text size (Small / Normal / Large, applied live by `HallFontScale.set_text_factor`), colorblind filter (Off / Red-weak / Green-weak / Blue-yellow), reduced motion; each button taps to the next choice, saved to `user://settings.cfg` |

## Failed quests cost standing

A win pays `HallRules.standing_for_win` (rank + 1). A failed quest costs half of that,
rounded up (`HallRules.standing_for_loss`: ranks F and D cost 1, C and B cost 2, A and S
cost 3; G costs 1). The loss never sinks standing below `GuildUpgrades.MINIMUM_STANDING`:
`play_quest` clamps it, so the Day Report shows only what was actually lost. Assign Party's
standing chip reads "Win +N · Fail −M standing", and a failed quest's letter in the Day
Report gets a red "−M standing" tag.

## Injuries, the retreat and deaths

Fight injuries follow the quest's odds, not its rank (`QuestInjuries`, `Scripts/Quest Creator/quest_injuries.gd`).
Each combat encounter hurts someone with chance `target(odds) x party size / the rank's average encounter
count`, so the average fight injuries **per hero** match `INJURIES_BY_ODDS`: 0.1 at 130% or more, 0.2 at 100%,
0.35 at 90%, 0.5 at 80%, 0.7 at 70%, 0.9 at 60%, 1.2 at 50% or less (linear between). A solo hero is no likelier to
be hurt than each member of a party. The encounter counts (`EXPECTED_COMBATS_BY_RANK`) are measured from
`generateResults`' loops, so re-measure them if those loops change. The story matches: a fight says "INJURED" only
when `injure_character` actually ran, and the two `_search` failure lines no longer claim an injury.

- **The retreat:** on a failed quest every living hero takes one more injury after the fights
  ("The party was beaten back and everyone was INJURED in the retreat").
- **Deaths:** `generateResults` rolls win or loss before the fights. A hero who set out Healthy or Sore can't die
  on a won quest: `injure_character(false)` stops them at Gravely hurt. On a lost quest, or for a hero who set out
  Hurt or worse, four injuries in total still kill. Assign Party's picker tags a hero who is Hurt or worse with a red
  "At risk" chip next to their health chip.

## Game Over

The run ends when the guild can never send anyone out again (`HallMain.is_run_over`):
nobody is alive (patients in a Hospital bed count as alive), nobody in today's For Hire
costs what you have, and no recruit ever will. That means standing is at or below
`GuildUpgrades.MINIMUM_STANDING`, or tomorrow's recruit price is already more than your
gold (that's the cheapest a recruit can be, and it never goes down; see Recruits). Recruits are free on days 1-2, so it can't happen then. It's
checked when a new day starts (after the Day Report), after a release, and when the
scene loads. The ledger's numbers come from `HallMain.run_stats`, tallied as you play.
**Found a New Guild** resets the autoloads to Day 1 and loads `hall_main.tscn` again.
`Scenes/Playtest/scenario_game_over.tscn` opens straight onto the ledger.

A red **Last hero standing** strip shows under the header when the guild is one death
from falling (`HallMain.is_one_death_from_falling`). That means one hero is alive, nobody
in today's For Hire is affordable, and either tomorrow's recruit price is more than your
gold or standing is within `DANGER_STANDING_MARGIN` of the floor. The Welcome card's
"Don't run out of heroes" row explains the rule.

A milder gold **Guild in trouble** strip uses the same spot when the red one isn't showing
(`HallMain.trouble_reason`, rules in `HallLedger.trouble_reason`). It shows when
`TROUBLE_FAILURES` (2) or more quests were lost over the last `TROUBLE_WINDOW_DAYS` (2) played
days, or half or more of the living roster is Hurt or worse. The failure count is kept in
`run_stats.failed_by_day` (read with `.get`, so old saves just show no strip).

Tapping the gold coin or the standing shield in the header drops a parchment card
from it (`HeaderPopup`; tap anywhere else to close it). The **gold** card shows what
the quests sent tonight pay if they all win and about how much at today's odds, then
where gold goes (hiring, gear, building upgrades) with a price tag that turns green when
you can pay it. The **standing** card shows the rank quests center on and a two-way
meter: the red half fills as standing nears `MINIMUM_STANDING` (recruits stop coming),
the green half fills toward the next milestone, a quest rank or a building level. The
numbers come from `HallWallet` (static functions); the milestones are built from
`HallRules` and `GuildUpgrades` tuning, so they follow it.

## Intro crawl

A new run opens on a story crawl (`Scenes/Overlays/Day/overlay_intro.tscn`) before Pip's
Day 1 tutorial (or the Welcome card when the tutorial is off): who the player is, how
they came to inherit the guild, and why (it must grow strong enough to face the Demon
King), in the credits' gold ink on black. It moves like the
credits (`CrawlRoll`, shared with them): it scrolls itself, any touch hands it to the
player, and **Open the Doors** appears once the bottom is reached. Pressing it sets
`HallMain.is_intro_seen`, which is saved, so each save sees the crawl once. Closing the
game before pressing it shows the crawl again next time. Saves from before the crawl
existed load as already seen. Playtest scenarios skip it.

The story is a placeholder. Edit the `INTRO STORY TEXT` block at the top of
`overlay_intro.gd` (one entry per paragraph, BBCode allowed), then check it with Debug
tools' **Replay intro**.

## Tutorial pacing

While Pip's tutorial is on, controls it hasn't taught yet keep their place but show no text
or badge, are greyed, and do nothing (`OverlayTutorial.UNLOCK_DAY`):

- After the first letter, Pip hides on Day 1's Day Report the same way (just a ring on the
  Day 2 button), so the player can scroll the whole report before starting Day 2.
- Applicants, hero pages and Deny open on Day 2. Once Pip has shown Applicants, Pip hides
  (no dim, every button usable, just a ring on the Quests tab) so the player can hire or
  not, and picks the Day 2 walkthrough up again when they open Quests.
- Skip tutorial lifts these.
- The Guild tab (Day 10, `GuildUpgrades.UNLOCK_DAY`) and Items (Day 5,
  `ItemShop.UNLOCK_DAY`) are locked by day in every run, tutorial or not, and look the
  same while locked: blank, greyed, no badge.

Pip's portrait is its own scene (`Scenes/Components/pip_portrait.tscn`). After about a
minute on the same tutorial step (counting only while Pip is on screen), every few seconds
there's a chance Pip flickers into Demon Pip for a moment, then back. A new step starts the
minute again. The art, its framing and the flicker numbers are set on that scene.
- Locks come from the day and the saved skip flag, so saves are unchanged.

## Final battle, credits and freeplay

`HallMain.FINAL_DAY` (50) has a single quest, the final battle (`entry.final`). It's a
random S-rank quest for now. The `FINAL QUEST CONTENT` / `FINAL QUEST STORY` comments in
`hall_rules.gd` (`build_day_quests`, `play_quest`) and `FINAL QUEST DEFEAT TEXT` in
`overlay_credits.gd` mark where the real quest goes.

Ending Day 50 opens the credits roll (`Scenes/Overlays/Run End/overlay_credits.tscn`) instead of the
Day Report. The night's letters are still in the Menu's "Last night's report". The roll
scrolls by itself after a moment. Any touch, drag or wheel hands it to the player, and
Reduced Motion turns the auto-scroll off. The button appears once the bottom is first
reached and stays, so the player can scroll back up.

- **Won:** **Begin Freeplay** (`HallMain.start_freeplay`) sets `GameState.is_freeplay`
  and opens Day 51, and Pip explains freeplay (it runs even if the tutorial was skipped).
  From then on, quests can roll past S into **S++** (`CreatedQuest.QuestDifficulty.SPP`).
  Every quest's stat requirement and gold also grow by `HallRules.FREEPLAY_SCALE_PER_DAY` (2%) for
  each day past 50, without a cap. Game Over still applies.
- **Lost:** the run ends (`HallMain.final_battle_lost`). The defeat roll stands in for the
  Game Over ledger and ends on **Found a New Guild**.

Run records (gold spent, items found, building levels, longest-serving hero) come from
`HallLedger.build_run_records`. `Scenes/Playtest/scenario_final_battle.tscn` starts on Day 50.

### Adding your team credits

The "Made By" block near the end of the roll reads `Data/credits.tres`, a
`CreditsList` (`Scripts/Credits/`). Edit it in the Godot editor:

1. Double-click `Data/credits.tres` in the FileSystem dock.
2. In the Inspector, expand **Entries** and click **Add Element**.
3. Click the new empty slot and pick **New CreditEntry**.
4. Fill in **Section** (the heading, e.g. "Art"), **Name**, and **Contribution**.
5. Drag elements to reorder them, then save.

Entries that share a Section are grouped under one heading, in the order the section first
appears. Entries with an empty Name are skipped.

## Colorblind filter

`Themes/Styles/colorblind_filter.gdshader` is a full-screen daltonize pass on a CanvasLayer
(layer 100) at the bottom of `hall_main.tscn`, so it recolours everything, overlays and
art included. It moves the colour differences a player can't see into ones they can.
It doesn't fake colourblindness. When it's Off the rect is hidden and costs nothing.
`strength` on the material (0-1) softens it.

## Training Yard and Hospital

Both live on the Upgrades tab's **Facilities** half (`Scenes/Rows/Buildings/home_section.tscn`, one building plan each). The rules
live in `Globals/guild_upgrades.gd` (`run_night()`, called by End Day before the quests
are played out), and the tuning numbers sit at the top of that file. Like building upgrades,
both open with the Guild tab on Day 10 (`GuildUpgrades.UNLOCK_DAY`); before that, heroes heal at home.

- **Training:** a hero in a slot gets +`TRAINING_STAT_GAIN` to the stat they picked each
  night. Slots stay filled from day to day. Heroes can be Healthy or Sore, but not in a bed.
  **Trainees can't be sent on quests**: take them out of their slot first. "Move here"
  pulls a hero out of a quest party and into a slot.
- **Healing:** at home injuries heal one level at a time, each taking
  `HOME_HEAL_NIGHTS` (Sore 2, Hurt 4, Gravely 6). In a Hospital bed a hero heals
  `HOSPITAL_STAGES_PER_NIGHT` stages every night (levels 1-2: one stage, level 3+: two,
  so Gravely hurt takes two nights). Heroes in a bed can't go on quests, and they go
  home on their own once they're Healthy.
- **Bed fee:** every patient costs `GuildUpgrades.nightly_fee()` gold a night, which is
  `HOSPITAL_FEE_PER_NIGHT` (20) × (standing rank + 1), so 120 at rank S. It is charged at
  End Day, before healing. Discharging a hero before then stops the charge. Beds are paid
  in the order heroes were admitted; when gold runs out, that patient and every later one
  go home to heal there, and gold never goes below 0. The Admit button reads
  "Admit · N gold/night" (disabled without the gold), a bed row shows the rate, and the Day
  Report lists "Hospital: −N gold" and who "went home: no gold for a bed". Revive needs the fee too.
- **Revive:** Hospital level 5 brings one fallen hero back per run, Gravely hurt and in a bed.
- The Day Report's header has an "At home" line with who trained and who healed.

## Recruits

Each morning's new applicants keep up with the guild (`HireScaling`, tuning at the top of
`Scripts/Hall/Rules/hire_scaling.gd`; called from `CharacterContainer.refresh_hireable_characters`).

- **Stat budget:** the higher of the standing floor (`BASE_POINTS` 17 + `POINTS_PER_RANK` 4
  per standing rank) and `POWER_FRACTION` (85%) of the living roster's average base stat
  total (Armory bonus, gear and Pluck left out). Freeplay multiplies it by
  `HallRules.freeplay_scale`, like quests. The role's +3 comes on top as before, and the
  stats' spread grows with the budget.
- **Standouts:** on `STANDOUT_CHANCE` (35%) of mornings one applicant gets
  `STANDOUT_BONUS` (×1.25) points. Nothing labels them; the higher stats and price do.
- **Price:** the day's price (`GuildCharacter.recruit_cost_for_day`) plus `PRICE_PER_POINT`
  (10g) per point over the standing floor. Days 1-2 stay free. The day's price is the
  cheapest a recruit can be, so the Game Over check still uses it.
- **Roster surcharge:** each living hero above `HIRE_PRICE_FREE_HEROES` (3) adds
  `HIRE_PRICE_PER_HERO` (15%) to a recruit's price (`HireScaling.roster_price`, read through
  `CharacterContainer.hire_price`). The hire card, the hero screen and the charge all use that
  one number, taken at the moment of the tap. Free recruits stay free. The saved `cost` is
  still the base price.
- Released heroes who come back keep their own stats and their 2× price.

## Quest growth

A won quest grows the party in one of two ways, based on the odds it was sent at
(`HallRules`, tuning at the top of `hall_rules.gd`):

- **Good odds train a stat.** The good-odds threshold is `train_odds_for(rank)`: F 60%,
  D 65%, C 70%, B 75%, A 80%, S and S++ 85%. A win at or above it gives every party member
  +`TRAIN_STAT_GAIN` to one stat and no Pluck. One coin flip for the whole party picks the
  stat: the quest's favored stat or the region's favored stat
  (`CreatedQuest.REGION_FAVORED_STAT`).
- **Riskier odds build Pluck.** A win below the threshold gives Pluck by
  `PLUCK_GAIN_BY_ODDS`, the same as before. The threshold rises with rank, so more
  high-rank wins pay Pluck.

Assign Party's odds caption shows which one a win would give ("win to train Defense or
Power" or "win for +2 Pluck"), and the Day Report's sign-off names what the party gained.

Looks come from the theme, not from overrides: a label is `TitleLabel`, `CapsLabel`,
`ItalicLabel` (or `TitleLight` / `ItalicLight` / `LabelLight` on wood), a panel is
`PaperCard`, `PlanCard`, `TornPaper`... and a button is `GoldButton`, `WoodButton`,
`PaperButton` or `SealButton`. Pick one in the inspector (*Theme > Type Variation*) rather
than overriding colours or styles on the node, so a reskin reaches it.

## Bosses

`HallRules.BOSS_DAYS` (10, 20, 30, 40, 50) are boss days: the board shows only the day's boss quests
(`HallRules._build_boss_entries`), all `milestone` entries, built from the written stories in
`External Content/Quest Stuff (Test)/Milestone Story Parts.txt` by `CreatedQuest._initMilestoneVars`.
Every boss has the boss requirement spike (`requirement_scale`) and pays 300 + 150 x rank gold.

| Day | Boss | Seats | Rank | Favored stat | Region |
|---|---|---|---|---|---|
| 10 | Bone Drake | 3 | C | Defense | Boglands |
| 20 | Resurrected Bone Drake, and the Necromancer | 3 and 3 | B | Power / Wisdom | Ashen Wastes / Glass Mountains |
| 30 | Demon General at the Blood Moon Cult's portal | 5 | B | Sleaze | Ashen Wastes |
| 40 | King Bernard and King Alastair, two Demon Generals | 4 and 5 | A | Power and Defense / Wisdom and Sleaze | Boglands / Glass Mountains |
| 50 | THE DEMON KING (the final battle, `final`) | 8 | S | Pluck | Windswept Meadows |

Bigger parties need more: the requirement scales with seats / 2. The Assign screen lists empty seats in a
flow container (they wrap) and seated heroes in a column, so eight seats fit at 720 wide. The Demon King's
last story line ends the main story with a victory. Only day 10's result feeds the Game Over "Bone Drake" stat.

## Difficulty

Quest requirements climb on a staircase (`HallRules.difficulty_scale`). Before day 5 they are at base. From day 5 they drift up 1.5% a day, and each boss passed (days 10, 20, 30, 40, 50) adds a 15% step, so day 11 asks 1.255x and day 49 asks 2.275x. The scale freezes at day 50; freeplay then keeps climbing through `freeplay_scale`. Boss quests get a further spike on top (1.35x, or 1.15x for the final battle). Gold rewards do not scale with the staircase, only the stats a quest asks for, and the player sees the effect as lower odds on Assign Party. Freeplay is the exception: `freeplay_scale` still scales gold as well as requirements.

Building upgrades are gated by standing (`GuildUpgrades.UPGRADE_STANDING_REQ`): levels 2 to 5 need standing 5, 15, 30 and 50.

## Gear rarity

Shop stock and quest gear (reward items and finds) roll their rarity in
`StandardItem.get_rarity`. The guild's standing rank (the "Quests center on rank X" rank,
not the quest's own rank) unlocks the top tiers at flat odds:

| Guild rank | Legendary | Mythic |
|---|---|---|
| F, D | 0% | 0% |
| C | 1% | 0% |
| B | 5% | 1% |
| A | 5% | 2% |
| S (and freeplay) | 10% | 5% |

The rest is split between Common, Uncommon and Rare (`LOW_TIER_WEIGHTS`, 35 : 25 : 20). A
quest's rank shifts that split toward Rare but doesn't change the Legendary or Mythic odds.
Named gear never rolls. Tuning is at the top of `standard_item.gd`.

## Music and ambience

The `Music` autoload (`Globals/music.tscn`) plays a song and the hall's background
ambience while the player plans the day. Both fade out when End Day is pressed (with
`night_fall`), stay silent through the quest travel screen, the Day Report, boss crawl and
credits, and fade back in when **New Day** starts the next day (`HallMain.start_new_day`).
They pause rather than stop, so an ordinary day picks the song up where it left off. On a
boss day (`HallRules.BOSS_DAYS`: 10, 20, 30, 40, 50) the Demon King's theme plays instead,
from the top. A run that reopens mid-night stays quiet until the next day, and Game Over
fades them out. The songs (`planning_song`, `boss_song`), the ambience (the `Ambience`
player's stream), the fade times and each player's volume are set in the Inspector on
`music.tscn`; the song plays on the `Music` bus and the ambience on the `Ambience` bus.

## Debug tools

Menu > **Debug tools** (shown while `GuildUpgrades.SHOW_DEBUG_BUTTONS` is on) holds
cheats for testing. The rules are in `Scripts/Hall/Debug/hall_debug.gd` (`HallDebug`), and the sheet
is `overlay_debug`. The first time in a run it only shows a warning and **Enable debug
tools**. Enabling makes the run a **debug run** (`HallMain.is_debug_run`): it is never
saved again, so the last save on disk stays as it was before the tools were used. A new
run starts with saving back on. **Check for update** (see "Web updates and the build line")
sits next to "Save runs" above the warning, so it doesn't need a debug run either.

- **Time:** skip to the next day (training and healing still run; no quests, no report;
  blocked on the final battle day outside freeplay), or jump to day 10 / 50 (a skip
  repeated, so For Hire and healing move on as usual). A jump is silent until the day it
  lands on (`Sfx.is_muted`, which holds back the music and ambience too, so only the
  landing day picks the song), and a skip cuts off the last dawn's sound if it's still playing.
- **Wallet:** gold and standing steps (`HallDebug.GOLD_STEPS`, `STANDING_STEPS`).
- **Guild:** add a free hero (needs a free bed), add a random item to the Inventory, heal
  everyone (the dead come back if there's a bed), max every building, reset upgrades.
- **Run:** reroll today's quests and For Hire, skip the tutorial, replay the intro crawl
  (on any day; off while Pip is talking).

None of it counts toward the Game Over ledger or the credits (`run_stats`).

## AI playtesting

`/playtest` (`.claude/skills/playtest/SKILL.md`) runs AI personas (`.claude/agents/playtester-*.md`) against a scratch copy of the project, using the `tools/playtest/` scripts and the debug-only bridge scene (`Scenes/Playtest/agent_bridge.tscn`, `Scripts/Playtest/agent_bridge*.gd`, excluded from exports). The bridge instances the hall, seeds the RNG (`--seed`) in `_enter_tree`, before the hall rolls day 1's heroes, hire pool, shop and quests, so every persona starts from the same state. It changes game state only through hall actions (apart from the `--test-hooks` test commands; launch flags apply settings).

- **Rules mode** (min-maxer, cautious-planner, reckless-gambler, typical-player): `state` returns a snapshot built from hall queries, `plan` applies a day's actions, `end_day` plays the night. Runs can go all the way to day 50.
- **Eyes mode** (first-timer, skimmer, accessibility, genre-veteran): only `screenshot`, `tap`, `swipe` and `wait`, like a player. It needs a window, so it isn't headless.
- **Run log:** the bridge sets the run logger's AI target, so rows carry `persona` and `seed` and go to `user://run_log_ai.csv` and the Google Sheet's `AI Raw` tab, with the `AI Day Ends`, `AI Runs`, `AI Summary` and `AI Charts` tabs mirroring the human ones. Human rows are unchanged.
- **Apps Script redeploy:** the web app must be redeployed with a new version of `Scripts/Playtest/run_log_apps_script.gs` before AI rows reach the sheet. Until then the bridge's `status.sheet` is `not_redeployed`, rows stay local, and the report shows a banner.
- Reports go to `Docs/playtests/` (see its README).

## Saving and offline play

**Dev switch:** saving is **off by default** (`HallSettings.DEFAULT_SAVE_ENABLED`), so
every launch starts a fresh Day 1. Tick "Save runs" in Menu > Debug tools (shown while
`GuildUpgrades.SHOW_DEBUG_BUTTONS` is on; it's there before you enable the tools, so
turning saving on doesn't make a debug run) to turn it on; the choice is kept in
`settings.cfg`. Off means the save is neither loaded nor written (the file on disk is
left alone). Flip the default to `true` before a release.

With saving on, the run saves itself. Close the game at any point (the browser tab, the home-screen app,
or the desktop window), open it again, and the hall picks up where it was with a
"Welcome back" toast instead of the Welcome card. `Scripts/Hall/Save/hall_save.gd` (`HallSave`)
holds the whole format:

- **When:** after every refresh (every action ends in one), when the app goes to the
  background, and right after End Day plays the night out. The night's report (or the
  final battle's credits) is saved as already showing, so closing during the
  "Going on a quest" screen or the dusk can't replay the night with new dice. An unchanged run isn't written again.
- **Where:** `user://run_save.dat`, with `run_save.bak` (the save before it). On the web,
  `user://` is the browser's IndexedDB, and `HallSave` asks the browser to keep it
  (`navigator.storage.persist()`). Settings stay in their own `user://settings.cfg`.
- **What:** the day, wallet, buildings, Training Yard and Hospital, roster, For Hire,
  released heroes, gear, Shop stock, today's Board and parties, the run's tallies, the
  open report / credits / Game Over, and Pip's progress. Not the open tab or menus.
  A tutorial day cut off halfway starts again from its first step.
- **Shared objects:** each hero, item and quest is written once in a numbered table, and
  everywhere else (parties, training, `curr_user`, reports) holds a reference like
  `{"$character": 3}`, so a hero in three lists is still one hero after loading.
- **New fields:** a new `GuildCharacter`, item or `CreatedQuest` property that matters
  between sessions goes in `CHARACTER_FIELDS` / `ITEM_FIELDS` / `QUEST_FIELDS`. A new
  piece of run state on `HallMain` or an autoload goes in `build_snapshot` and
  `apply_snapshot`, read there with `.get(key, <fresh-run value>)`.
- **Old saves keep loading:** additions need nothing. Each object is built fresh and only
  the saved fields overwrite it, and `apply_snapshot` falls back to the fresh value for
  anything missing, so an old save just gets defaults for new things. A breaking change
  needs a step: renaming or removing a saved field, changing a saved value's meaning or
  units, or reordering a saved enum. Bump `SAVE_VERSION` and add a `_migrate_N_to_N+1` step
  to `HallSave._migration_steps()`; `HallSave.migrate` runs the steps in order on load (the
  how-to is in its doc comment). Only a save from a *newer* version is turned away.
- **Backup (Menu > Backup save):** the browser can clear its storage, so players can
  keep a copy themselves. **Save backup file** opens the phone's share sheet (Save to
  Files, Drive, email…) or downloads a `.txt` on a desktop. **Copy save code** puts the
  same text on the clipboard. **Load backup file** / **Paste save code** (two taps: they
  replace the run) bring one back. A code is `FGMSAVE1:` + base64(gzip(the snapshot
  bytes)), about 5 KB of text on day 4 (`HallSaveTransfer`). The device side
  (`HallWebFiles`) uses JavaScript on the web: the Web Share API, a download link,
  `window.prompt` for pasting, and a hidden file input. Off the web it uses
  `user://backups`, the clipboard, and a native file dialog. Export works with saving
  off; an import turns "Save runs" on, writes the save, and reloads the hall into it.
  Old backup codes migrate the same way old saves do.
- **Starting over:** Game Over's "Found a New Guild" and the Menu's **Abandon run** (two
  taps) delete the save. Playtest scenarios never load or write it (`uses_save_file` is
  only true when the hall is the scene root).
- **Offline:** the Web export is a PWA, so after one online visit the service worker
  serves the game files with no connection. Its home-screen icons come from the
  project icon (`icon.svg`) while the preset's icon fields are empty.
- **iPhone:** a home-screen app has its own storage, separate from Safari. A run started
  in a Safari tab doesn't carry over to the installed app, and Safari can clear a tab's
  storage after about a week unused (installed apps are kept).

## Things to watch in the playtest

- Do players compare quests on the Board, or go straight to Next Quest?
- Do they use the quest strip to move picks around, and does keeping drafts feel right?
- Do they buy upgrades during the day, or only from the End Day check?
- Is the Day Report short enough? Does anyone open the stories?
- Do they notice the Guild badge each morning?

## Files

Scenes and their scripts use the same folder names: a scene in `Scenes/X/` has its script
in `Scripts/UI/X/`.

- `Scenes/hall_main.tscn` + `Scripts/Hall/hall_main.gd`: state, every game action, refresh
- `Scripts/Hall/Rules/`: `hall_rules.gd`, `hall_ledger.gd`, `hall_wallet.gd`, `hall_gear.gd`: quest building and payout, run-over checks and the Game Over numbers, the gold and standing popups' numbers, gear rules (static functions, no state)
- `Scripts/Hall/Save/`: `hall_save.gd`, `hall_save_transfer.gd`, `hall_settings.gd`, `hall_web_files.gd`: the saved run, backup codes, saved settings, moving a code on and off the device
- `Scripts/Hall/Style/`: `hall_style.gd` (ink colours, stat / injury / odds tables, quest-type, building and item-icon tables, icon table, text helpers, restyles), `hall_fx.gd` (animations), `hall_font_scale.gd`
- `Scripts/Hall/Web/`: web update checks and the Menu's build line. `Scripts/Hall/Debug/`: the Debug tools and the run logger
- `Scenes/Shell/`: nav and toast; `Shell/Header/`: the header (day, next-boss countdown, counters, danger strip) and its gold and standing popups
- `Scenes/Tabs/`: Board, Guild, Upgrades, Shop
- `Scenes/Screens/`: Assign Party, Character
- `Scenes/Overlays/`: `Day/` (End Day check, Quest travel, Day Report, Boss crawl, Welcome, the Assign Party move popup; the tutorial coach is script-only), `Run End/` (Game Over, Final Battle credits), `Menu/` (Menu, Accessibility, Backup save, Debug, update prompt), `Items/` (equip picker, take-off confirm)
- `Scenes/Rows/`: list rows. `Quests/` (quest row, quest tab, party seat, picker row), `Heroes/` (roster and hire cards, applicant peek), `Buildings/` (Training / Hospital card, row and heading, upgrade card), `Items/` (pack and shop tiles, equip picker row, gear row), `Day End/` (report entry, story line, plan row, upgrade suggestion, roll call)
- `Scenes/Components/`: chip, portrait, stat strip, odds bar, divider, seal button, rolled-up scroll tag, crawl sections
- `Scenes/Playtest/` + `Scripts/Playtest/`: scenes that start a run partway in
- `Data/credits.tres`: the team credits for the credits roll (see Adding your team credits)
- `Sprites/` (`Hall Icons/`, `UI Textures/`) and `Fonts/`: every image, icon and font (placeholders; see `Sprites/README.md`)
- `Themes/Styles/` + `Themes/hall_theme.tres`: one StyleBox per surface, and the theme with every named look

### Editing

Same conventions as Flow and Ledger. Every screen, row and widget is an authored scene,
and scripts only fill in text, show/hide nodes and instance rows. Each script has a header
comment naming its scene, a **TEXT** section with every message as a constant, a **NODES**
section of `@onready var _x = %X` (unique names in the scene), then `setup(main)` and
`refresh()`. Game state and actions live only in `hall_main.gd` (SETTINGS at the top:
milestone day, release cost, dusk timings). Quests per day and quest ranks are in
`hall_rules.gd`, toast time in `hall_toast.gd`. Screens call its actions and never change
game state themselves.

Anything that sits inside a ScrollContainer must let touches through, or a drag that
starts on it won't scroll on a phone. `PanelContainer` and `Button` default to Mouse
Filter **Stop**, which swallows the drag. `hall_main.refresh()` ends with
`DragScroll.fix_tree(self)` (`Scripts/UI/Components/drag_scroll.gd`), which sets every Stop control
inside a scroll list to **Pass**. Buttons there also get a tap-vs-drag check, so a scroll
that starts on a button scrolls instead of pressing it. A row you can tap extends
`TapPanel` (`Scripts/UI/Components/tap_panel.gd`); a tap on a button inside it belongs to the button,
not the row. Something built outside a refresh, inside a scroll list, needs its own
`DragScroll.fix_tree(...)` call.

### Web updates and the build line

The web build is a PWA, and its service worker serves the game files cache-first, so a
plain reload can keep running an old deploy. `Scripts/Hall/Web/hall_web_update.gd` switches to a
waiting deploy at start-up (the page reloads and the saved run comes back), or shows a
toast if one turns up mid-game. The Menu's bottom line (`Scripts/Hall/Web/hall_build_info.gd`)
names the commit and time of the build that's running: the deploy workflow writes
`External Content/build_info.txt` (gitignored), and without it the line says "Build dev".
To check a phone, compare that line with the latest commit on `master`, or tap
**Check for update** in Menu > Debug tools. The workflow also publishes the stamp next to
`index.html` (`build_info.txt` on the site), and the button fetches that one (cache-busted)
and compares it with the build's own. If they match it toasts "You're on the newest
version". If not, a popup (`overlay_update_confirm`) shows both stamps, warns when the run
isn't being saved, and offers **Export save** (a backup file, as in Backup save),
**Cancel** and **Update**. Update saves the run, then tells the service worker to fetch the
new deploy and switches to it as soon as it's installed, falling back to a plain reload
after 15 s (`HallWebUpdate.update_now`). Off the web, the button only toasts that checks
need the web build.

## Known issues (in the game systems, not changed here)

- Dead adventurers are shown greyed out and can't be picked in this UI, but the game
  systems themselves don't stop them.
- Quest text typos ("ATTACHING") come from the quest data.
