# Profitmancer

Make gold with your professions and the auction house on **WoW Forever**.

- **Addon:** [CurseForge](https://www.curseforge.com/wow/addons/profitmancer)
- **Website:** [doublevb.github.io/grimoire-ah](https://doublevb.github.io/grimoire-ah/)

## What's new in 1.4.0

- **Recipes window** (`/pfm recipes`, or the Recipes tab under the profession window): recipes of all 9 professions with required skill, reagents, craft profit, where to get them and recipe price, plus icons, search and filters.
- **Guidance to NPCs:** compass arrow and world map pin to vendors and trainers (`/pfm stop`), TomTom supported.
- **Export recipes** is now a tab under the profession window.
- **Options window** redesigned with categories, including a Recipes page.
- **Sale pop-up minimums:** set a minimum quantity or amount.
- **Sale alerts and history:** quantity and price are read from your sold auctions while the auction house is open; the history uses the real sale price.

Not every source or position is known: some recipes have none yet.

1.3.9 added the on-screen sale notification and clearer sale messages. All release notes: [`releases/discord/discord-posts.txt`](releases/discord/discord-posts.txt).

## The 3 parts

| Part | Role |
|---|---|
| In-game addon | Shows prices, crafting cost and profit directly in the game |
| Website | Companion: prices, estimated sales, recipe profitability |
| Cloud scan | Reads every auction house every 10 min and publishes the prices |

## The addon

- **Tooltips:** vendor price, AH price, sales per day, crafting cost, profit.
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

1. A GitHub Actions workflow (`.github/workflows/ah.yml`, script `scripts/fetch-ah.mjs`) runs every 10 min.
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
