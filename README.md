![The trading terminal between two production lines in Exchange Lab](screenshots/terminal.png)

# Galactic Exchange

Buy and sell goods from a trading terminal on Nauvis in **Factorio: Space Age 2.1**. Turn surplus steel into copper for a stalled circuit line, save the credits for later or choose a different import for the next shipment.

**[Download 0.3.0 on Factorio Mods](https://mods.factorio.com/mod/galactic-exchange)** · **[Roadmap](ROADMAP.md)** · [Build and play](PLAYTEST.md) · [Market rules](ECONOMY.md) · [Changelog](mod/changelog.txt) · [Report a problem](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new)

## Choose what you can trade

The catalog follows your team's research by default. Change **Settings → Mod settings → Map → Trading catalog** at any time.

| Mode | Available goods |
| --- | --- |
| **Unlock with research** | Products from enabled recipes, basic raw materials and resources unlocked by relevant research or planetary discoveries. |
| **All items** | The full catalog as soon as you have a terminal. Exchange Lab always uses this mode. |

The full catalog has **283 tradable items** in our Space Age 2.1.25 test installation, including science packs, machinery and filled barrels. Each item supports both buying and selling. Trade uses normal quality. Loose fluids, blueprints and cursor tools stay out of the market.

![Market showing stock, prices and a steel sale with a linked copper purchase](screenshots/market.png)

## Your first shipment

1. Start **Exchange Lab** with 1,200 steel and 1,500 iron plates in the terminal. Leave **Sell** at 100 steel and **Buy with proceeds** enabled.
2. Select **Queue shipment**. At the opening quote of 6.50 per plate, you earn 585 credits after freight. The first shipment buys **325 copper plates**.
3. Open **History** to check the trade. Select **Inventory** to move the copper into your factory.
4. To import something else, select **Buy**, search for an item such as `green circuit` and choose **Set as import**. Select the goods you want to sell and review the estimate before you queue.

The screenshot above shows the lab after eight shipments and three idle cycles. Steel now sells for 4.24 and copper costs 1.89. The same 100 steel would bring back 202 copper.

| Tab | What you can do |
| --- | --- |
| [Market](screenshots/catalog.png) | Search by item name, filter by category or stock, compare prices and enter an exact quantity. |
| [Orders](screenshots/orders.png) | Pause, resume or cancel the shared shipment before departure. |
| [History](screenshots/history.png) | Review the last 50 settlements, including fees, deliveries and credit balances. |

![Eight shipments and the resulting credit balance in Exchange Lab](screenshots/history.png)

Regular play requires **Orbital trade** research. Shipments depart every **five game minutes** or every **15 seconds** in the lab. Each team shares a balance and one pending order. Prices for new goods are fixed and provisional. Only iron, steel and copper respond to trade volume.

## Try the original browser challenge

[Play online](https://marat-ctrl.github.io/factorio-galactic-exchange/) or [download the HTML file](https://github.com/Marat-ctrl/factorio-galactic-exchange/raw/refs/heads/main/index.html). This separate three-item prototype gives you four shipments to bring home 1,000 copper plates. Start with two steel shipments, then compare the return on selling iron directly.

## Roadmap

The proposed next step for **0.4.0** is recurring shipments with stock reserves. Keep enough steel for your factory and automatically trade the surplus for copper. [See the roadmap for automation, circuit controls and supply contracts](ROADMAP.md).

## Help balance the catalog

[Open an issue](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new) if an item unlocks too early, a recipe makes unlimited credits or you find an unexpected price. Include the catalog mode, item name and any other active mods.

All screenshots on this page come from Factorio 2.1.25 running Exchange Lab. A test driver queued trades through the mod's interface handlers. The terminal sprite and credit icon originated in ImageGen. [Art notes](ART.md) · [Earlier concepts](art/exchange/)

Independent fan project.
