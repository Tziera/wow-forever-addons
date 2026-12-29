# Dungeon Level Guide

A movable, resizable list of the dungeons in **WoW: Forever** that suit your
current level, within an adjustable ± margin, with their quests and shortcuts
to the map and the Group Finder.

## Features

- **Dungeons for your level.** Each dungeon's level is read from the Forever
  client's own data. The list shows the dungeons within ± the margin of your
  level (5 by default). Change the margin with the `+`/`−` buttons or
  `/dlg range <n>`.
- **Group Finder aware.** Dungeons that the Group Finder offers you right now
  are marked `[LFG]`. By default only those are shown. `/dlg widen` also
  shows the rest of the dungeons within your margin.
- **Dungeon quests.** `+` in front of a dungeon expands its quests. The
  tooltip shows who gives each quest and where. For a quest in a chain, it
  shows where the chain starts.
  In Uldaman a chain is listed together, each step set in under the first.
  Steps that have nothing to do with the dungeon share one grey row, such as
  `... 5 steps`, that counts down and goes away once they are done. The
  tooltip shows every step and the next one to take, and a click marks that. Click a quest to put a pin on the map where
  it is picked up. Right-click removes the pin. The colour shows each
  quest's status: not picked up, in your log, ready to hand in (blue), or
  handed in (grey and dimmed). The other faction's quests
  and quests you have already done can be hidden. A quest done outside the
  instance, but against its elites, is listed last and tagged `(outside)`.
- **The map opens only if you ask for it.** A click sets the pin and the
  arrow; open the map yourself with M. With `/dlg map` (or the checkbox in
  the options) a click opens the map too, but a map opened by an addon
  carries its taint in the pins it draws, and opening the map yourself in
  combat later can then give a "blocked from an action" error.
- **Run times.** With DungeonJournal installed, the tooltip shows how long
  your completed runs of the dungeon took: the average, and the fastest and slowest. The run is completed when
  DungeonJournal says so: the last boss and all the bosses it needs are dead,
  but not rares or summoned bosses. A run counts only if you were within the
  dungeon's level span, which the addon notes when the run starts. Runs from
  before that count if they gave at least 1,000 XP, since a run done far
  above the dungeon's level gives little or none. Completed runs are saved
  for the account, so every character adds to the same times.
  A run where a boss was skipped never becomes completed in DungeonJournal.
  If the last boss died, its time runs to that kill, and it is shown on a
  line of its own: "With a boss skipped".
- **Learns new dungeon quests** that you pick up in play, either from the
  quest text naming a dungeon or from progress made inside a dungeon. With
  Zone Level Guide installed, learned quests also get their quest giver and
  location.
- **Settings panel** (`/dlg gui`) with all filters in one place, and a count of
  what each filter is hiding right now. Also available under Esc → Options →
  AddOns.
- **Hidden in a raid group**, if you tick it in the options (off by
  default). The panel comes back as it was when you leave the raid.
- The −/+ beside the close button folds the panel up to its title bar, like
  Blizzard's quest tracker, and unfolds it to the height it had.
- Seven looks: `warm` (default), `flat`, `blizzard` and `minimal`, plus
  `elvui`, `details` and `pfui` to match those addons.
- Snaps to Zone Level Guide and Turn-In Queue: drop one panel within a few
  pixels of another's edge and they move together.

## Commands

| Command | Does |
|---|---|
| `/dlg` | Show/hide the panel |
| `/dlg gui` | Open the settings panel |
| `/dlg range <n>` | Set the ± level margin (0–15) |
| `/dlg widen` | Also show dungeons in your margin that the Group Finder does not offer, or go back (`/dlg lfgonly` does the same) |
| `/dlg faction` | Show/hide the other faction's quests |
| `/dlg done` | Show/hide quests you have already done |
| `/dlg map` | Open the map on a click, or only set the pin (default) |
| `/dlg clear` | Remove the map pin |
| `/dlg learned` | List the dungeon quests learned this session |
| `/dlg style <name>` | `warm`, `flat`, `blizzard`, `elvui`, `details`, `pfui` or `minimal` |
| `/dlg font <n>` | Text size, 6–24 |
| `/dlg alpha <n>` | Background opacity, 0–100 |
| `/dlg baralpha <n>` | Background opacity of the title bar alone, 0–100; `list` makes it follow the list again |
| `/dlg reset` | Put the panel back in its default position and size |
| `/dlg position [name]` | Take the panel's position and size from another character on this account, by name or the start of one; without a name it lists them. The options page has the same as *Take position and size from*. Nothing is taken over unless you pick it. A character that took another's position is not offered to the others until you move or resize its panel yourself. |
| `/dlg lfg` | Report what the client offers of the Group Finder API |
| `/dlg levels` | Mob levels measured this session (elites only; non-elites, mostly the mobs' pets, are listed apart, and so is a group of elites a few levels below the rest, such as the elite pets in Razorfen Kraul) |
| `/dlg copy` | Reopen the last report in a box you can copy from |
| `/dlg layout` | Show how the panel measured its text |

Drag the title bar to move the panel, and the bottom-right corner to resize
it. Settings are saved per character; the dungeon quests and mob levels
learned in play are saved for the account, so an alt starts with them.

## Installation

Put the `DungeonLevelGuide` folder in `World of Warcraft/_forever_/Interface/AddOns/`.

## Credits and licence

By Tziera. Licensed under the GNU General Public License v3.0 or later, see
`LICENSE.txt`.

- The dungeon quests, their quest givers, locations and factions come from
  the Classic data of [Questie](https://github.com/Questie/Questie)
  (GPL-3.0), which in turn comes from the cMaNGOS and VMaNGOS projects.
- Some quests and levels come from
  [WoW Forever Builds](https://github.com/Boco10/WoWForeverBuilds-Addon)
  (MIT License, see `LICENSE-WoWForeverBuilds.txt`).
- Dungeon levels are read from the Forever client's `LFGDungeons` and
  `ContentTuning` tables via [wago.tools](https://wago.tools).
- The fonts in `Fonts/` are Alegreya Sans, Barlow Semi Condensed, Cinzel,
  PT Sans Narrow and Source Sans 3, under the SIL Open Font License. Their
  licence files are included in that folder.
