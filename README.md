![Galactic Exchange — an orbital freight terminal above Nauvis](art/banner.png)

# Galactic Exchange

A dynamic trading market for **Factorio: Space Age**. Sell surplus production, buy scarce materials and decide when to switch exports as demand shifts.

**[Play the browser demo](https://marat-ctrl.github.io/factorio-galactic-exchange/)** · [Market rules](ECONOMY.md) · [Terminal concept](ART.md) · [Give feedback](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new)

> **First playable build · 0.1.0** — [Build the mod and try Exchange Lab](PLAYTEST.md) in Factorio 2.1 with Space Age. Sell iron or steel and import copper at fixed prices. The browser demo explores the planned dynamic market.

## Interface concept

[![Market interface concept showing steel prices, freight and a copper purchase](art/exchange/source/market.png)](art/exchange/)

**[Explore the interface and sprite pack](art/exchange/)** · [View all 18 icons](art/exchange/preview.png)

This mockup shows how a player could queue a shipment from the factory floor. The pack includes a static terminal, transparent icons in three sizes and design notes for Market, Orders and History.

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
| A · Dynamic market | A trading terminal on Nauvis with separate input and output belts | Do prices change what you produce? Can a save reload without duplicating cargo? |
| B · Supply contracts | Automated deliveries, circuit controls and dedicated reserves | Can a factory fulfill recurring orders unattended and recover from a missed delivery? |
| C · Corporate economy | A supply network linking producers to an orbital shipyard | Can a shortage spread between companies and resolve when supply returns? |

Trade stays optional throughout Space Age. The long-term goal is to fund and supply an orbital shipyard across several industries.

[![Trading terminal concept with two cargo lanes and an overhead crane](art/terminal.png)](ART.md)

## Help shape the market

[Open an issue](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new) with your export volume, cargo choices and final copper count. Which shipment made you change your strategy? If you found a single strategy that always wins, we'd like to hear about it.

Independent fan project. The banner, interface concept and sprites were created with ImageGen.
