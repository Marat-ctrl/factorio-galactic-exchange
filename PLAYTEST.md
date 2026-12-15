# Galactic Exchange 0.2.0

Tested with Factorio 2.1.25, Steam for Mac ARM64 and Space Age. The mod and browser demo have separate economies.

## Run Exchange Lab

1. Run `python3 tools/build.py` from the repository root. Copy `dist/galactic-exchange_0.2.0.zip` into a separate test mod directory without unpacking it.
2. Start the game with `--mod-directory "/path/to/test-mods" --load-scenario galactic-exchange/exchange-lab`. Keep Space Age enabled.
3. The lab opens the market with 1,200 steel and 1,500 iron plates on hand. Leave **Steel plate** at 100 and **Buy copper with proceeds** enabled.
4. Choose **Queue shipment**. You can pause, resume or cancel under **Orders**. After the first departure, **History** should show 325 copper at a zero credit balance. Open **Inventory** to check the plates. Use **Open market** to return.
5. The steel quote has dropped from 6.50 to 5.50. Queue another 100 steel to see the effect of selling into a falling market. An idle cycle lets the price recover. Clear the checkbox to bank credits and buy copper separately.

A departure takes place every 15 game seconds in the lab and every five game minutes in regular play. The clock runs on shared boundaries, so your first wait may be shorter.

## Regular play

Research **Orbital trade** after space science and processing units. The research takes 100 units of automation, logistic, chemical and space science at 30 seconds each. Craft a terminal with 50 steel plates, 20 advanced circuits, 5 processing units and 2 steel chests. Place it on Nauvis. Only the lab scenario grants a free building or supplies.

- All terminals on a force share credits, quotes and **one pending order**. An open window requires the character to stay within reach. Closing it leaves orders intact.
- Use the slider or the minus and plus buttons. Export 1–10 lots of 100 iron or 20 steel. A linked import uses only the sale proceeds after 10% freight. Separate copper orders allow 1–1,000 plates within budget.
- Each order settles against the quote at departure. A paused order can encounter different prices after resuming. Missing export cargo or a blocked standalone purchase retries next cycle. An import that fits only partly leaves unspent credits and completes once. Removing the terminal cancels its pending shipment.
- One 48-slot inventory stores all cargo. The two belts on the sprite are decorative. Use filtered inserters. Only normal quality is traded. Placement uses a pressure condition of 1,000 hPa.
- The graph keeps 12 quotes per commodity. The ledger keeps 50 completed trades. All transactions are manual. Automatic rules, separate physical ports and contracts are future work.

## Regression tests

Copy `tests/control.lua` into `scenarios/gx-test/control.lua` under a disposable Factorio write-data directory. Use the same test mod directory as above. Run Factorio with `--test-scenario gx-test --check-unused-prototype-data`. Success requires a zero exit status and the final pass message. The scenario exercises research unlocks, hand crafting, placement, the GUI lifecycle, quality, inventory capacity, settlement and mining. It directly calls the shipped market module with a separate account table.

For the button-handler check, extract a second copy of the mod in a separate test directory, append `tests/gui.lua` to that copy's `control.lua` and run the same scenario. This invokes the registered click handler against live GUI elements and checks the shared balance and inventory. Never ship this instrumented copy.

For persistence, use another fresh disposable copy and append only `tests/persistence.lua` to its `control.lua`. Run `--create /absolute/path/to/new-checkpoint.zip`, then `--test-save /absolute/path/to/new-checkpoint.zip` with that same test mod. This fixture replaces initialization for the test. It sells one lot before saving and verifies that the remaining steel and credits survive a new process before spending the credits.
