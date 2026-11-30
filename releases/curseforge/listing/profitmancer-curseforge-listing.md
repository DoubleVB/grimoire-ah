# Profitmancer — CurseForge listing

## Project name
Profitmancer

## Summary (one sentence)
Shows each item's vendor price, auction house market price and crafting profit right in its tooltip.

## Category
Auction & Economy (secondary: Professions, Tooltip)

## Game version
WoW Forever (Interface 16001)

## Description

### What's new in 1.4.0
- **Recipes window** (`/pfm recipes`, or the Recipes tab under the profession window): required skill, reagents, craft profit, where to get each recipe and its price.
- Compass arrow and world map pin to vendors and trainers (`/pfm stop`), TomTom supported.
- Export recipes is now a tab under the profession window.
- Redesigned options window with categories, including a Recipes page.
- Sale pop-up minimums: set a minimum quantity or amount.
- Sale alerts read the quantity and price from your sold auctions while the auction house is open. The sales history uses the real sale price and shows the money received.

**Profitmancer adds three short lines to every item tooltip, so you know at a glance what an item is worth and whether crafting it pays off.**

- **Vendor** – what an NPC sells it for (in green when that is cheaper than the auction house), otherwise what an NPC pays you for it.
- **AH** – the market price (average of the cheapest 15 % of listings) and, with the optional price updater, how many sell per day.
- **Craft** – the cost of the reagents (cheapest of vendor or AH for each one) and the profit or loss when you sell the result at the auction house.

Hold **Shift** for the details: lowest buyout, quantity listed, 24 h sales, the profession and skill of the recipe, the nearest vendor with coordinates, how many recipes use a reagent and its most profitable use.

Covers 2,000+ recipes from Alchemy, Cooking, Blacksmithing, Leatherworking, Tailoring, Engineering, Enchanting, Mining (smelting) and First Aid. English and French.

### Recipes window
Type `/pfm recipes` or click the Recipes tab under the profession window. Browse the recipes of all 9 professions with their icons, required skill, reagents and craft profit. See where to get each one (trainer, vendor, drop, quest) and what the recipe costs (vendor, trainer, auction house or Merchant's Favor). Search by name, or filter by not learned, learnable now and source.

Click to get a compass arrow or a world map pin to a vendor or trainer (TomTom supported). Right-click the arrow or type `/pfm stop` to stop. Window size, other faction vendors, arrow size, lock and arrival distance, map pin and TomTom are set on the Recipes page of the options. Not every source or position is known: some recipes have none yet.

### Where the prices come from
- **Auctionator** (recommended): Profitmancer uses the prices from your own Auctionator scans, and updates as soon as you scan.
- **Hourly cloud prices** (optional): every WoW Forever auction house (Alliance, Horde, Blackwater) is scanned every hour through the Blizzard API. The free price updater on the Profitmancer website keeps the addon's price file up to date, with 24 h sales for every item. Prices load at login or with `/pfm reload`.

### Minimap button and commands
- Minimap button: left click loads the latest prices, right click shows the status, drag to move it.
- `/pfm recipes` recipes window · `/pfm stop` stop the guidance · `/pfm options` options.
- `/pfm` status · `/pfm reload` load the latest prices · `/pfm detail` always show the details · `/pfm minimap` hide/show the button · `/pfm nag` reminders on/off · `/pfm off` / `/pfm on`.

### Companion website
Rankings of the most profitable crafts, leveling guides, shopping lists for Auctionator, sales history and a catalog of every item at the auction house: https://doublevb.github.io/grimoire-ah/grimoire-alchimiste.html

### Credits and license
- Data from ForeverDB.net (https://foreverdb.net)
- Profitmancer is released under the GPL-3.0 license: https://github.com/DoubleVB/grimoire-ah/blob/main/LICENSE

---

**FR** — Profitmancer ajoute trois lignes dans l'infobulle de chaque objet : prix PNJ, prix à l'hôtel des ventes (et ventes par jour) et profit du craft. Maintiens Maj pour le détail. Fonctionne avec Auctionator, ou avec les prix horaires du programme de mise à jour disponible sur le site. La version 1.4.0 ajoute la fenêtre des recettes (`/pfm recettes`) avec une flèche et un pin vers les vendeurs et formateurs quand leur position est connue.

## Changelog (1.4.0)
- **Recipes window** (`/pfm recipes`, or the Recipes tab under the profession window): required skill, reagents, craft profit, where to get each recipe and its price.
- Compass arrow and world map pin to vendors and trainers (`/pfm stop`), TomTom supported.
- Export recipes is now a tab under the profession window.
- Redesigned options window with categories, including a Recipes page.
- Sale pop-up minimums: set a minimum quantity or amount.
- Sale alerts read the quantity and price from your sold auctions while the auction house is open. The sales history uses the real sale price and shows the money received.
