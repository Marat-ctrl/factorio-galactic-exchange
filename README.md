![Trading terminal between the iron and copper lines in Exchange Lab](screenshots/terminal.png)

# Galactic Exchange

A trading mod for **Factorio: Space Age 2.1**. Turn surplus iron and steel into copper. Sell the same cargo repeatedly and buyers offer less. Switch products or wait for demand to recover.

**[Build and play 0.2.0](PLAYTEST.md)** · [Try the browser demo](https://marat-ctrl.github.io/factorio-galactic-exchange/) · [Market rules](ECONOMY.md) · [Report a problem](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new)

## Your first shipment

Open **Exchange Lab** and queue 100 steel plates. At the opening quote of 6.50, you earn 585 credits after freight. Leave **Buy copper with proceeds** enabled and the first shipment delivers 325 copper plates. The next steel quote drops to 5.50.

![Market tab with a twelve-quote steel chart and a live freight estimate](screenshots/market.png)

The screenshot shows the same market after eight trades and three idle cycles. Steel has recovered to 4.24. At that price, 100 steel buys 196 copper. Selling the 500 iron plates it took to make that steel would buy 211 copper instead.

| Tab | What you can do |
| --- | --- |
| **Market** | Compare quotes, adjust the quantity and preview the fee, delivery and remaining credits. |
| **[Orders](screenshots/orders.png)** | Pause, resume or cancel the shared shipment before departure. |
| **[History](screenshots/history.png)** | Check the last 50 settlements for cargo, freight and balance changes. |

The lab runs a departure every **15 seconds**. Regular play uses **five game minutes** and requires Orbital trade research. The current build supports one pending order per force, one shared terminal inventory per building and normal-quality plates only.

## Browser challenge · Can you restart the circuit line in four shipments?

Your copper belt is empty. Your iron chests are full. You can sell 500 iron plates now or smelt them into 100 steel plates. Steel pays more on the first run. By the third, your biggest buyer has enough.

1. Leave the export slider at 500 and ship steel twice.
2. Compare the payouts. Pick a cargo for the next two shipments.
3. Try to bring home **1,000 copper plates**. Reset and see how little iron you can spare while still hitting the target.

The demo runs locally in your browser. You can also [download the single HTML file](https://github.com/Marat-ctrl/factorio-galactic-exchange/raw/refs/heads/main/index.html) and play offline.

```mermaid
flowchart LR
  O[Iron ore] --> F[Smelting]
  F --> R[Factory reserve] --> E[Electronic circuits]
  F --> X{Surplus}
  X --> I[Iron plates]
  X --> S[Smelt again] --> T[Steel plates]
  I --> B[Exchange]
  T --> B
  B --> C[Credits] --> M[Copper imports] --> W[Copper cable] --> E
  B -. Falling demand .-> X
```

## From one terminal to a galactic economy

| Phase | What you build | What we want to test |
|---|---|---|
| A · Dynamic market | A terminal with shared storage, price history and a shipment queue | Do prices change what you produce? Can a save reload without duplicating cargo? |
| B · Supply contracts | Automated deliveries, circuit controls and dedicated reserves | Can a factory fulfill recurring orders unattended and recover from a missed delivery? |
| C · Corporate economy | A supply network linking producers to an orbital shipyard | Can a shortage spread between companies and resolve when supply returns? |

Trade stays optional throughout Space Age. The long-term goal is to fund and supply an orbital shipyard across several industries.

## Trade ledger

![History tab with eight settled shipments in Exchange Lab](screenshots/history.png)

The screenshots on this page were captured in Factorio 2.1.25 using the Exchange Lab scenario. The test driver queued trades through the mod’s interface handlers. [Earlier artwork and interface concepts](art/exchange/) are archived separately.

## Help shape the market

[Open an issue](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new) with your export volume, cargo choices and final copper count. Which shipment made you change your strategy? If you found a single strategy that always wins, we'd like to hear about it.

Independent fan project. The terminal sprite and credit icon originated in ImageGen. [Art notes](ART.md).
