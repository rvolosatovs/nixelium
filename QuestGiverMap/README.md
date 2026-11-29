# Quest Giver Map

Shows every quest giver you can pick a quest up from right now on the world
map, for World of Warcraft: Forever.

Hover a pin to list the giver's quests with their levels, colored by
difficulty like the quest log. Badges next to a pin mark class quests,
profession quests and dungeon quests.

Quests are filtered the way Questie filters them: level, race, class,
profession skill, reputation, prerequisite quests, chains, mutually exclusive
quests, breadcrumbs and seasonal events. Quests you have done or are on are
hidden.

## Requirements

[Questie](https://www.curseforge.com/wow/addons/questie), which ships the
QuestieDB addon this one reads its data from.

## Options

In **Options → AddOns → Quest Giver Map**, in **Key Bindings → AddOns**, or
with a slash command:

| Command       | Option                                                        | Default |
| ------------- | ------------------------------------------------------------- | ------- |
| `/qgm low`    | Show low-level (grey) quests                                  | on      |
| `/qgm levels` | Show quest levels under the pins                              | off     |
| `/qgm soon`   | Show quests up to 5 levels above yours, on greyed-out pins    | off     |

`/qgm` on its own prints how many pins and quests are on your current map.

Pin tooltips also work with the gamepad soft cursor.

## Credits

Quest, NPC and object data come from QuestieDB, and the list of quests that
never show up from Questie's quest blacklist, both by the
[Questie](https://github.com/Questie/Questie) team.
