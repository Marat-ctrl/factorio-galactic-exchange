# Galactic Exchange roadmap

[Play 0.3.0 on Factorio Mods](https://mods.factorio.com/mod/galactic-exchange) · [Market rules](ECONOMY.md) · [Share feedback](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new)

Our next goal is to let a factory trade surplus goods without starving its own production lines. Trade should stay optional throughout Space Age. The milestones below are proposals and may change with playtesting.

## Phase A · Manual trading

| Milestone | What shipped |
| --- | --- |
| 0.1.0 | A trading terminal on Nauvis, the Exchange Lab scenario and in-game regression tests. |
| 0.2.0 | Scheduled shipments, shared credits, price history and a trade ledger. |
| [0.3.0](https://mods.factorio.com/mod/galactic-exchange) | Two-way trading, search, filters, exact quantities and a choice between research unlocks and the full catalog. |

The full catalog covers 283 goods in our Space Age 2.1.25 test installation. New goods use fixed prices. Only iron, steel and copper respond to trade volume.

## Phase B · Automation and supply contracts

### 0.4.0 · Proposed next milestone

A player should be able to tell the terminal to keep 500 steel plates in reserve, sell up to 100 surplus plates per departure and spend the proceeds on copper.

- [ ] Add a repeat option to shipment orders with a stock reserve and a per-shipment limit.
- [ ] Show the next planned shipment and explain when a rule is waiting for stock or space.
- [ ] Keep pause and cancel controls available for recurring orders.
- [ ] Review prices and research unlocks reported by players before expanding the demand model.

**Playtest goal** — With 560 steel in storage, the example rule sells 60. With 500 left, it waits. Saving and reloading must preserve the rule and never duplicate a delivery.

### Later milestones

- [ ] Expose prices, credits, stock and time to departure to the circuit network.
- [ ] Let circuit signals enable or suspend trade and set price limits.
- [ ] Introduce supply contracts with quantities, delivery windows and completion bonuses.
- [ ] Test how manual orders and contracts share a terminal when a delivery is missed or storage fills up.

## Phase C · Orbital shipyard concept

Explore a shared construction project where players supply metals, machinery and electronics to an orbital shipyard. Start with visible material requirements and progress. Consider linked suppliers only if they give players useful choices beyond the existing price system.

## How to help

[Open an issue](https://github.com/Marat-ctrl/factorio-galactic-exchange/issues/new) with your catalog mode, game version and a trade you would like to automate. For balance reports, include the item, quantity, quoted price and research stage.
