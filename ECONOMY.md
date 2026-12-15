# Market rules for 0.3.0

The exchange uses one ledger per team (Factorio force). The terminal that placed the order supplies the export and receives the import. Extra terminals share the same credits, prices and single order slot.

## Catalog

In **Unlock with research**, the exchange lists products of enabled, visible recipes, excluding recycling. Basic resources are available from the start. Specific technologies add raw resources and byproducts, such as uranium ore after uranium mining and scrap after discovering Fulgora. Discovery can unlock trade before the first visit to a planet. **All items** skips these checks. Both modes allow buying and selling every listed item.

The catalog comes from the active item prototypes, so counts may vary with other mods. It includes science packs, machinery, raw materials and filled barrels. Loose fluids, hidden items, plans and selection tools are outside the catalog. Only normal quality trades. The terminal skips damaged goods, armor with equipment installed and labeled vehicles. Avoid storing personalized items in the trading terminal.

## A shipment from start to finish

1. Choose one item and an exact quantity. A sale can also name a different item to buy with its proceeds. A standalone purchase requires enough credits to queue.
2. At departure the market checks the terminal, catalog access, current prices and stock. A paused order waits. A missing terminal or a newly locked item cancels the order. A sale waits until the entire export is available.
3. The terminal deducts **10% freight** from export revenue, rounded up to 0.01 credit. A linked import uses only the new revenue after freight. A separate purchase draws on the team balance.
4. Only delivered units are charged. A standalone purchase with no space waits for another departure. A partial delivery completes the order and leaves the remaining credits on account. A completed sale always pays out, even if none of its linked import fits.
5. The ledger records the settlement and the next quotes take effect. The market keeps 12 quotes and the last 50 completed trades.

### Example

Sell 100 steel at 6.50 for 650 credits. Freight costs 65, leaving 585. At 1.80 per copper plate the terminal can buy 325 plates. If only 200 fit, the purchase costs 360 and your account gains 225 credits. The order is complete.

## Pricing

New items use fixed reference prices. The [catalog](mod/catalog.lua) assigns prices to common materials and estimates other prices from the ingredients, crafting time and output of a recipe with the same ID. Items without a matching recipe use a stack-size estimate. These prices are provisional. Alternate recipes, productivity and spoilage can affect the real cost of production.

Only three quotes move. Prices are stored as integer hundredths of a credit. The opposite side stays at its opening price.

| Quote | Opening | Range | Update after departure |
| --- | ---: | ---: | --- |
| Sell iron plate | 1.00 | 0.50–1.00 | Drop by 0.03 per 100 sold, rounding the total drop up to a cent. Recover 0.05 when none sell. |
| Sell steel plate | 6.50 | 3.25–6.50 | Drop by 0.01 per plate sold. Recover 0.33 when none sell. |
| Buy copper plate | 1.80 | 1.80–3.00 | For purchases, raise by 0.01 per started group of 25, less 0.05, with a minimum increase of zero. Recover 0.05 when none are bought. |

See the [playtest guide](PLAYTEST.md) for setup and the [settlement code](mod/market.lua) for the calculation. The separate browser challenge uses its own three-item rules.
