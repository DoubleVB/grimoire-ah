# Profitmancer

Make gold with your professions and the auction house on **WoW Forever**.

- **Addon:** [CurseForge](https://www.curseforge.com/wow/addons/profitmancer)
- **Website:** [doublevb.github.io/grimoire-ah](https://doublevb.github.io/grimoire-ah/)

## What's new in 1.4.3

- **Recipes window:** Shift+click a recipe, item or reagent to link it in chat or search it in the auction house.
- **Sales > Listed:** unit prices and the listed total no longer get divided by the stack size.
- **Sales / Shop lists tabs:** they now always close when you click Buy, Sell or Auctions.

1.4.2 added the "Easy to sell" leveling guide and corrected 154 recipe skill levels.

- **Leveling guide (website):** new default "Easy to sell" mode: it favours crafts the AH actually buys, and each step shows sales per day.
- **Recipe skill levels:** 154 recipes corrected for Forever (e.g. Shadoweave Pants learned at 175, not 190).
- **Reagents:** 5 tailoring bags use 1 more cloth; SAF-T Tabs, Pincer Bites and Skywall Souffle fixed.

1.4.1 took the AH cut off craft profits; 1.4.0 added the recipes window, NPC guidance and a new options window; 1.3.9 added the on-screen sale notification and clearer sale messages. All release notes: [`releases/discord/discord-posts.txt`](releases/discord/discord-posts.txt).

## The 3 parts

| Part | Role |
|---|---|
| In-game addon | Shows prices, crafting cost and profit directly in the game |
| Website | Companion: prices, estimated sales, recipe profitability |
| Cloud scan | Reads every auction house several times an hour and publishes the prices |

## The addon

- **Tooltips:** vendor price, AH price, sales per day, crafting cost, profit after the AH cut.
- **Profession windows:** profit per recipe, % chance of a skill point, shopping list.
- **Recipes window:** every listed recipe with skill, reagents, profit, source and price, and an arrow to vendors and trainers.
- **Cooldowns:** transmutes, Mooncloth, etc., for all your characters.
- **Auction house tabs:** sales history, Auctionator-compatible shop lists.
- **Commands:** `/pfm options`, `/pfm recipes`, `/pfm stop`, `/pfm gains`. English and French.

## Install automatic prices (Windows, optional)

One line in PowerShell:

```
irm https://doublevb.github.io/grimoire-ah/install.ps1 | iex
```

Or download [`Profitmancer-WoW-Forever.zip`](https://github.com/DoubleVB/grimoire-ah/raw/main/releases/github/Profitmancer-WoW-Forever.zip), extract it and run `Installer-Profitmancer.bat`.
Prices reload at login, on `/reload` or on a left click on the minimap button.

## How it works

1. A GitHub Actions workflow (`.github/workflows/ah.yml`, script `scripts/fetch-ah.mjs`) restarts itself at :25 and :45 each hour (a 10 min schedule is the backup).
2. It reads the Blizzard API for every market (server type × faction).
3. It publishes the results to the **`data`** branch (rewritten on each scan, no history).
4. The addon and the website read that branch.

Blizzard publishes its data about once an hour. Unchanged data is not stored twice.

## Development

No dependencies. Run `npm run dev`, then open http://localhost:5173.

## Run your own scan

1. Fork the repository (public).
2. *Settings → Secrets → Actions*: add `BLIZZARD_CLIENT_ID` and `BLIZZARD_CLIENT_SECRET`.
3. Optional: variables `REGION` (`eu`) and `NAMESPACE` (`dynamic-forever-eu`).
4. *Actions → Scan AH → Run workflow*.

GitHub pauses scheduled workflows after 60 days of inactivity: click *Enable workflow*.

## Credits & license

- Data from ForeverDB.net (https://foreverdb.net)
- Profitmancer is released under the GPL-3.0 license: see [`LICENSE`](LICENSE).
- Not covered by that license: third-party content such as Wowhead-derived data (website, `data/`) and World of Warcraft names and assets (Blizzard Entertainment).

## Further reading

- [`docs/ROADMAP.md`](docs/ROADMAP.md): planned work
- [`docs/SECURITE.md`](docs/SECURITE.md): security
- [`docs/MIGRATION-GRIMOIRE.md`](docs/MIGRATION-GRIMOIRE.md): migrating from Grimoire
- [`AUDIT.md`](docs/AUDIT.md): detailed audit
