# Galactic Exchange 0.3.0

Tested on Factorio 2.1.25 with Space Age on a Mac running the Steam version. The interface is in English.

## Build and launch

1. From the repository root, run `python3 tools/build.py`. Copy `dist/galactic-exchange_0.3.0.zip` into your test mod directory. Keep the ZIP intact. Use a copy of your save when testing an upgrade.
2. Keep Space Age enabled. To try the included scenario, launch Factorio with `--mod-directory "/path/to/test-mods" --load-scenario galactic-exchange/exchange-lab`.
3. Exchange Lab opens a terminal containing 1,200 steel and 1,500 iron plates. Select **Queue shipment** with the default 100 steel and **Buy with proceeds** enabled.
4. Watch the timer under **Orders**. After departure, **History** should show 325 copper delivered and a zero balance. Open **Inventory** to check the plates. Use **Open market** to return.

The lab always opens the full catalog and runs a departure every 15 game seconds. Regular play uses five game minutes. All terminals depart on the same clock, so your first wait may be shorter.

## Regular play

Research **Orbital trade** after space science and processing units. The technology takes 100 units each of automation, logistic, chemical and space science at 30 seconds per unit. Craft a terminal with 50 steel plates, 20 advanced circuits, 5 processing units and 2 steel chests. Place it on Nauvis. The building occupies 5 × 5 tiles and requires 1,000 hPa.

Open **Settings → Mod settings → Map → Trading catalog**. The default **Unlock with research** uses your team's enabled recipes and resource discoveries. **All items** lets you trade late-game goods as soon as the terminal is available. The terminal research requirement stays in place. Switching back cancels a queued trade if either item becomes unavailable.

## Using the market

- Search by English item ID with spaces or hyphens. Try `processing-unit`, `processing unit` or `blue circuit`. Hover over an item to see its localized name and ID. Filter by category or **In stock**, then sort by stock, name or price.
- **Sell** exports an exact quantity. Clear **Buy with proceeds** to keep the credits. Load goods before departure.
- **Buy** spends saved credits. To fund a purchase with an export instead, select the desired import, choose **Set as import**, then select a different item to sell. Check the estimated delivery before queuing.
- Enter a whole number or use the slider, **−**, **+** and **Max**. The order limit is ten stacks or 10,000 units, whichever is smaller.
- A terminal has one shared 48-slot inventory. Use filtered inserters to route imports. The belts in the sprite are decorative. Keep the character within reach to use the window. Closing the window leaves orders intact.
- Use **Orders** to pause, resume or cancel. All terminals on a force share credits, quotes and one pending order. See [market rules](ECONOMY.md) for what happens if cargo or space runs out.

## Regression tests

Copy `tests/control.lua` into `scenarios/gx-test/control.lua` under a disposable Factorio write-data directory. Use the packaged mod and default research mode. Run Factorio with `--test-scenario gx-test --check-unused-prototype-data`. Check the exit status and the final pass message. This scenario checks research, hand crafting, placement, opening and closing the market, protected items, settlement, capacity and mining. It buys and sells one of each catalog item through the shipped market module using a separate test account.

For the interface test, extract a fresh copy of the mod in a separate test mod directory. Append `tests/gui.lua` to that copy's `control.lua` and run the same scenario. This switches catalog modes before research and calls the game's registered handlers on live GUI elements. It covers search, filters, quantity validation, a linked purchase, pausing, cancellation, settlement and the inventory shortcut.

For persistence, use another fresh disposable copy and append only `tests/persistence.lua` to its `control.lua`. Run `--create /absolute/path/to/new-checkpoint.zip`, then `--test-save /absolute/path/to/new-checkpoint.zip` with that same test mod. The fixture sells 20 steel and queues a purchase of 65 copper before saving. It checks the balance, quote, ledger and pending order after reload, then advances two departures to rule out duplicate delivery.

Keep all instrumented builds out of the release ZIP.
