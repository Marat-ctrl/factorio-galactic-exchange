<h1 align="center">Galactic Exchange</h1>
<p align="center">A trading terminal for <strong>Factorio 2.1</strong> with <strong>Space Age</strong>.</p>
<p align="center">
  <strong><a href="https://mods.factorio.com/mod/galactic-exchange">Install from Factorio Mods</a></strong> ·
  <a href="https://marat-ctrl.github.io/factorio-galactic-exchange/">Try the browser demo</a> ·
  <a href="ROADMAP.md">Roadmap</a>
</p>

![Trading terminal between two production lines in Exchange Lab](screenshots/terminal.png)

Your circuit line is out of copper and the steel buffers are full. Load the surplus into a trading terminal on Nauvis and buy copper with the proceeds, or save the credits for a later shipment.

## How trade works

- **Send a shipment.** Pick an item and quantity to sell. Link an import to the sale or use credits saved from earlier shipments.
- **Watch the quotes.** Selling iron or steel pushes its export quote down. Buying copper can push its import quote up. Other goods use fixed reference prices in 0.3.0.
- **Plan around departures.** In a regular game, shipments depart every five in-game minutes. Terminals on the same team share one balance and one pending order. Pause or cancel an order before departure.

![Market window with a steel sale funding a copper purchase](screenshots/market.png)

## Install and try your first trade

1. Install **Galactic Exchange** from the in-game mod browser or the [Factorio Mod Portal](https://mods.factorio.com/mod/galactic-exchange). Enable **Space Age**.
2. In a regular game, research **Orbital trade**, then build and place a terminal on **Nauvis**. To try trade immediately, use the included **Exchange Lab** scenario. [Scenario and setup instructions](PLAYTEST.md).
3. In Exchange Lab, leave **Sell** set to **100 steel plates**, keep **Buy with proceeds** enabled, and select **Queue shipment**. At the opening quote, the sale earns **585 credits after freight** and buys **325 copper plates**. In the lab, departures run every 15 game seconds.
4. Open **History** to check the delivery, then **Inventory** to move the copper into your factory.

![Shipment history showing completed trades and the credit balance](screenshots/history.png)

## Catalog and compatibility

| Setting | What the terminal can trade |
| --- | --- |
| **Unlock with research** (default) | Products from enabled recipes, basic raw materials, and resources unlocked by relevant research or planetary discoveries. |
| **All items** | The full catalog once a terminal is available. Exchange Lab uses this setting. |

Change the mode under **Settings → Mod settings → Map → Trading catalog**. The full catalog had **283 tradable items** in the Space Age 2.1.25 test setup; the exact count depends on the active mods. The terminal trades normal-quality goods. Filled barrels are supported, but loose fluids are not.

The [browser demo](https://marat-ctrl.github.io/factorio-galactic-exchange/) is a separate three-item challenge: bring home 1,000 copper plates in four shipments. It does not require Factorio and uses different market rules. You can also [download the HTML demo](https://github.com/Marat-ctrl/factorio-galactic-exchange/raw/refs/heads/main/index.html).

## What's next

The proposed **0.4.0** update adds recurring shipments with stock reserves: keep 500 steel plates for your factory, sell up to 100 surplus plates per departure, and use the proceeds for copper. This is planned, not available in 0.3.0. [Full roadmap](ROADMAP.md).

## Documentation and feedback

[Market rules](ECONOMY.md) · [Build and playtest](PLAYTEST.md) · [Changelog](mod/changelog.txt) · [Art notes](ART.md)

[Report a bug or a balance issue](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new). Include your Factorio version, catalog mode, item name and any other active mods. For a price issue, the quoted price and quantity are useful too.

Screenshots are from Exchange Lab in Factorio 2.1.25. The terminal sprite and credit icon originated in ImageGen. Galactic Exchange is an independent fan project.
