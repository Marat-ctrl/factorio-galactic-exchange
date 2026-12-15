# Galactic Exchange 0.1.0

A playable first pass for Factorio 2.1 with Space Age. Tested on the Steam Mac ARM64 build 2.1.25. The browser demo explores variable prices. The mod currently uses fixed prices and immediate settlement.

## Run the five-sale test

1. Build the ZIP with `python3 tools/build.py` from the repository root. Copy `dist/galactic-exchange_0.1.0.zip` into a separate test mod directory without unpacking it.
2. Start the game with `--mod-directory "/path/to/test-mods" --load-scenario galactic-exchange/exchange-lab`. Keep Space Age enabled.
3. The terminal opens beside your character. The inventory starts with 100 steel and 500 iron. The player also has one spare terminal.
4. Click **Sell 20 steel** five times. You should have 585.00 credits and no steel. Click **Buy up to 325 copper**. Expect 325 copper plates, 500 iron and a zero balance.

In a regular game, research **Orbital trade** after space science and processing units. The research takes 100 units of automation, logistic, chemical and space science at 30 seconds each. Craft a terminal with 50 steel plates, 20 advanced circuits, 5 processing units and 2 steel chests. Place it on Nauvis. Only the lab scenario grants a free building or supplies.

## Limits

- A single 48-slot inventory holds both exports and imports. The belts on the sprite are decorative. Use filtered inserters to sort cargo.
- Sell normal-quality cargo in lots of 100 iron or 20 steel. After 10% freight these pay 90 or 117 credits. All terminals in the same force share one account.
- Buying spends as many credits as available capacity allows at 1.80 per copper plate. Charges apply to delivered goods only.
- No delivery delay, order queue, price history, NPCs or automatic trading yet. The building is static. Placement uses a pressure condition of 1,000 hPa. Other mods could add matching surfaces.

## Regression tests

Copy `tests/control.lua` into `scenarios/gx-test/control.lua` under a disposable Factorio write-data directory. Use the same test mod directory as above. Run Factorio with `--test-scenario gx-test --check-unused-prototype-data`. Success requires a zero exit status and the final pass message. The scenario exercises research unlocks, hand crafting, placement, the GUI lifecycle, quality, inventory capacity, settlement and mining. It directly calls the shipped market module with a separate account table.

For the button-handler check, extract a second copy of the mod in a separate test directory, append `tests/gui.lua` to that copy's `control.lua` and run the same scenario. This invokes the registered click handler against live GUI elements and checks the shared balance and inventory. Never ship this instrumented copy.

For persistence, use another fresh disposable copy and append only `tests/persistence.lua` to its `control.lua`. Run `--create /absolute/path/to/new-checkpoint.zip`, then `--test-save /absolute/path/to/new-checkpoint.zip` with that same test mod. This fixture replaces initialization for the test. It sells one lot before saving and verifies that the remaining steel and credits survive a new process before spending the credits.
