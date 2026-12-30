# Recipe audit: site data vs ForeverDB

Our data is the Wowhead Forever snapshot (Nov 9 2026) in `profitmancer.html` (DATA, COOK, PROFX).
The addon's `Static.lua`/`Levels.lua` mirror it with no differences. We compare it with ForeverDB `data/foreverdb/Recipes.lua` (Nov 30 2026).
## Status (2026-12-30): ForeverDB data of Dec 30 applied
- 30 changes on 28 recipes: the 26 alchemy reagent cuts of the Dec 11 hotfix (4 flasks 30/10 -> 20/6, 22 elixirs and potions,
  Imbued Vial -> Crystal Vial on 5), checked against Blizzard's hotfix notes, plus Tin Bar and Coarse Grinding Stone colours
  that ForeverDB now verifies (flag 0).
- ForeverDB now verifies most trainer learn levels: unverified differences fell from 169 to 15 and suspect_classic from 88 to 23,
  and the newly verified values agree with ours.

## Status (2026-12-03): applied
- `scripts/apply-recipe-audit.mjs` applied 223 changes on 154 recipes (site + Static.lua + Levels.lua):
  129 learn levels, 84 yellow/green/grey, 9 reagent lists, 1 yield. Only levels with ForeverDB flag 0.
- The 129 learn levels are all recipe-item recipes; Wowhead Forever item tooltips confirmed a sample of 6.
- In-game truth (trainer window): Shadoweave Pants/Robe/Gloves/Shoulders/Boots = 175/180/190/195/200.
- 6 Slippers (tail 254001-254011) set to ForeverDB colours 140/145/145/145 by hand.
- Not applied: `fdb_unverified_differs`, `suspect_classic` (need in-game check), `fdb_no_data`,
  low-priority yields (same average), Goblin Rocket Boots (incoherent in ForeverDB).
- The findings below describe the data before this apply.

Rerun order: `node scripts/check-recipes.mjs` (read only, writes `data/recipe-audit.json`),
then `node scripts/apply-recipe-audit.mjs --dry`, then without `--dry`, then `node scripts/build-sources.mjs`.

## Top 10 findings (before apply)

1. **55 learn levels are our yellow value used as a fallback.** Our orange is 0 and our skill equals yellow. ForeverDB has verified data, usually 25 lower and marked as changed by Forever.
   This is the Shadoweave mistake again. Most are in bs (mithril, thorium, dark iron, radiant, imperial). Example: Heavy Mithril Pants 210 -> 185, Thorium Leggings 300 -> 275.
2. **48 bs recipe-item learn levels are 25 lower in ForeverDB** (`c=skill`, verified). Examples: Runed Copper Breastplate 80 -> 55, Frost Tiger Blade 200 -> 175, Ebon Shiv 255 -> 230.
   For these rows our orange also equals our skill.
3. **bs/lw yellow is 5 lower in ForeverDB on 47 bs + 16 lw recipes** (`c=skill`). Examples: Mithril Plate Bracers yellow 215 -> 210, Wolfshead Helm 225 -> 220.
4. **5 tailoring bags still use Classic reagents.** ForeverDB's Classic field equals ours, and Forever added 1 cloth: Green Woolen Bag and Red Woolen Bag (Wool 4 -> 5), Green Silk Pack (Silk 4 -> 5), Black Silk Pack (Silk 5 -> 6), Red Mageweave Bag (Mageweave 4 -> 5).
5. **Tailoring recipe items have yellow 0 and a high learn level on our side.**
   - Shadoweave Mask 245 -> 200 (yellow 215)
   - Admiral's Hat 240 -> 200
   - Cloak of Fire 275 -> 235
   - Argent Boots 290 -> 255
   - Festival Dress/Suit 250 -> 205
   - Felcloth Bag yellow 0 -> 260
   - 6 Slippers 150 -> 140 (yellow/green 0 -> 145)
6. **Our data bugs.**
   - Basic Campfire Kit (cook 279981): yield 0-0 and colours 0/0/20, against ForeverDB's 1 and 1/3/5.
   - Heavy Mithril Helm, Elemental Sharpening Stone, Heavy Leather Ball and Tin Bar have yellow 0.
7. **Reagent ids differ.**
   - eng SAF-T Tabs (260784) and SAF-T Copper Bomb (260793): ours lists 2570 Linen Cloak, ForeverDB lists 2589 Linen Cloth. Ours is very likely a bug.
   - cook Pincer Bites (263512) and Skywall Souffle (263509): ours 10284, ForeverDB 2678 Mild Spices. Souffle also differs in amount (6889 x2 -> x1).
8. **Goblin Rocket Boots (eng 7189): ForeverDB has learn level 130 with yellow 245.** The row is inconsistent, so check it in game before applying anything.
9. **169 "unverified" differences are all learn levels.** ForeverDB flag 1 means Classic trainer data.
   Ours is lower by 5-25 in 159 of them, which matches Forever lowering trainer levels (Shadoweave was 15 lower). Keep ours and do not apply.
10. **88 `suspect_classic` trainer recipes.** Both sources agree, but ForeverDB's value is unverified Classic data and our orange is 0 or equals yellow.
    Check them in game, priority bs Truesilver set (220-260), tail Black Mageweave (200-210), and eng (35 rows, 105-250).
    Many refining recipes (bars, leathers, bandages) really have orange = yellow, so this is a weak signal.

## Counts per profession

Ours/FDB is the number of recipes in each source. "Matched" is one-to-one: made item, then reagents, then skill.

| prof | ours | FDB | matched | FDB unmatched | verified differs | unverified differs | suspect_classic | known_ingame | fdb_no_data |
|---|---|---|---|---|---|---|---|---|---|
| alch | 176 | 196 | 176 | 20 | 1 | 0 | 2 | 0 | 19 |
| cook | 128 | 132 | 128 | 4 | 6 | 0 | 0 | 0 | 12 |
| bs | 429 | 506 | 429 | 77 | 148 | 50 | 21 | 0 | 16 |
| lw | 510 | 593 | 510 | 83 | 29 | 58 | 7 | 0 | 30 |
| tail | 409 | 471 | 409 | 62 | 34 | 59 | 9 | 5 | 38 |
| eng | 249 | 275 | 249 | 26 | 13 | 1 | 35 | 0 | 17 |
| ench | 56 | 262 | 56 | 206 | 2 | 0 | 2 | 0 | 8 |
| mine | 17 | 18 | 17 | 1 | 2 | 1 | 5 | 0 | 10 |
| fa | 30 | 32 | 30 | 2 | 9 | 0 | 7 | 0 | 11 |
| **total** | 2004 | 2485 | 2004 | 481 | **244** | **169** | **88** | **5** | **161** |

- Verified differences by field: skill 130, yellow 78, green 13, grey 4, reagents 9, yield 10.
- Unmatched: all 2004 of our recipes matched a ForeverDB row.
  - 481 ForeverDB rows are unmatched. 183 of them have no made item (180 enchant spells, which explains the enchanting gap). 19 are speculative (`sp`).
  - About 279 are real recipes the site does not list. Many are new in Forever (alch: Draught of Water Walking, Insulating Gniodine, Greater Holy Protection Potion...).
- Yield: 9 eng bombs/dynamites store ForeverDB's average (2-2 against 1-3). This is low priority, but the site could show the range.

## Categories

- `fdb_verified_differs`: ForeverDB's flag is not 1, or the field is a colour, reagent or yield value. The value is likely correct and `proposedValue` is ForeverDB's value.
  `yellowFallback`, `oursIsClassic` and `fdbSaysChanged` add evidence, and `priority` ranks the entries.
- `fdb_unverified_differs`: the learn level differs and ForeverDB's flag is 1 (Classic trainer data). There is no proposed value.
- `suspect_classic`: both sources agree, the flag is 1, the recipe comes from a trainer, and our orange is 0 or equals yellow. Check it in game.
- `known_ingame`: tail 10002=175, 10004=180, 10023=190, 10028=195, 10031=200. In-game truth: keep ours.
- `fdb_no_data`: ForeverDB has a placeholder, not data. This covers skill 0, skill 1 on auto-learned recipes, an empty "learned from", and yellow = green = grey stubs (camp items). Ignore these.
- Orange is compared only when it is non-zero and differs from both our skill and ForeverDB's skill (0 cases).

## Apply order (if approved)

1. The 55 `yellowFallback` learn levels (priority 7), then the other verified `skill` rows with `fdbSaysChanged`.
2. The reagent fixes: 5 bags, SAF-T x2 and cook x2, after a quick check in game.
3. The bs/lw yellow -5 rows, then the missing yellow values (ours 0).
4. Skip Goblin Rocket Boots, all unverified rows and all `fdb_no_data` rows.

The edits go to `profitmancer.html` (PROFX/COOK rows), then `Static.lua` and `Levels.lua` must be regenerated or synced.
