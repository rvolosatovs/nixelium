# World of Warcraft: Forever addons

| Addon                                        | What it does                                                                                                                |
| -------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| [Quest Giver Map](QuestGiverMap)             | Quest givers you can pick a quest up from now, on the world map. Needs QuestieDB.                                           |
| [Recipe Skill Levels](RecipeSkillLevels)     | A recipe's yellow, green and grey skill levels in the Professions window.                                                   |
| [Nameplate Class Icons](NameplateClassIcons) | Class and talent spec icons above other players' nameplates.                                                                |
| [Auction Prices](AuctionPrices)              | Auction prices on item tooltips, a recipe's reagent cost in the Professions window, and auctions' markup over vendor price. |
| [Auto Sell Junk](AutoSellJunk)               | Sells your junk when you open a vendor, as its Sell All Junk button does.                                                   |
| [Loot Roll Tooltip](LootRollTooltip)         | Keeps the selected item's tooltip up in the controller loot roll window.                                                    |

## Installing

Download an addon's zip from the
[releases](../../releases) and unzip it into
`World of Warcraft/_forever_/Interface/AddOns`.

With Nix, `overlays.default` provides each addon as a zip,
`pkgs.wow-forever-<name>`:

```sh
nix build .#quest-giver-map
nix build .#recipe-skill-levels
nix build .#nameplate-class-icons
nix build .#auction-prices
nix build .#auto-sell-junk
nix build .#loot-roll-tooltip
```

Each zip holds one top-level directory, the addon folder. Some files are
generated during the build (`QuestGiverMap/Hidden.lua`,
`RecipeSkillLevels/Levels.lua`), so the source directories do not load in game
as they are.

## Releasing

Releases are per addon. Bump `## Version` in the addon's `.toc`, commit, then
push a tag `<Addon>-v<version>`:

```sh
git tag QuestGiverMap-v0.2.0
git push origin QuestGiverMap-v0.2.0
```

The `Release` workflow checks the tag against the `.toc` version, builds the
zip and publishes it as a GitHub release. The changelog is the subjects of the
commits since the addon's previous tag that touch `<Addon>/` or
`nix/<addon>/`. A version containing `alpha` or `beta` is released as such.

If the `.toc` has a `## X-Curse-Project-ID`, the zip is also uploaded to that
CurseForge project, for the Forever game versions matching the `.toc`'s
`## Interface` list, with the slugs in `## X-Curse-Required-Dependencies` as
required dependencies. This needs a CurseForge API token
(<https://authors.curseforge.com/#/settings/api-tokens>) in the `CF_API_TOKEN`
repository secret.

## License

[MIT](LICENSE), except Quest Giver Map, which is
[GPL-3.0-or-later](QuestGiverMap/LICENSE) because it ships data derived from
Questie.
