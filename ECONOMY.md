# Market design

**0.2.0** implements the price model, manual orders and settlement. [Playtest notes](PLAYTEST.md) cover the shipped behavior. Price limits, automation and phases B and C remain design proposals.

## First shipment

Orbital trade requires space science and processing units. On Nauvis, build a terminal and use a priority splitter to feed the factory first. Route surplus plates to the export bay and send imported copper to the cable line. Start with zero credits. The first sale funds the first delivery.

The terminal should show quotes, buffered cargo, net proceeds, departure time and any reason a shipment is blocked. Future controls could set a minimum sale price and a maximum purchase price. Without an active order, cargo stays in the terminal. The browser demo combines both orders in one button.

## A · One market per force

A shipment leaves every five in-game minutes in regular play or every 15 seconds in Exchange Lab. All terminals in a force share a balance and quota. Extra terminals help route goods across factories without multiplying demand. The initial market accepts only normal-quality items. Fixed trade directions prevent immediate resale of imports. Science packs and planet-exclusive resources stay off the market.

| Product | Player action | Initial price (₡) | Range | Change per cycle |
|---|---|---:|---:|---|
| Iron plate | Sell | 1.00 | 0.50–1.00 | −0.03 per 100 plates sold, otherwise +0.05 |
| Steel plate | Sell | 6.50 | 3.25–6.50 | −0.20 per 20 plates sold, otherwise +0.33 |
| Copper plate | Buy | 1.80 | 1.80–3.00 | +0.01 per 25 plates purchased, rounding batches up, then −0.05 every cycle |

These are experimental values. Store prices in hundredths of a credit and clamp them after each update. A shipment carries one to ten lots of a single product. One lot contains 100 iron plates or 20 steel plates, following the [standard steel recipe](https://wiki.factorio.com/Steel_plate). The demo ignores productivity bonuses, energy costs and furnace capacity.

1. Lock prices for the cycle. Check the single pending order for this force. Fill whole lots only.
2. Deduct 10% freight and credit the shared account. Selling 100 steel plates at 6.50 ₡ yields 585 ₡.
3. Buy whole copper plates up to the available balance, order limit and receiving capacity. At 1.80 ₡, the first sale buys 325 plates. Carry leftover credits forward. A linked import draws only on this shipment’s earnings in the mod. A separate import draws on the shared balance. The demo assumes unlimited receiving space.
4. Update prices once using actual totals across the force. Splitting shipments between terminals cannot change the result. Skipping a cycle moves all prices toward their starting values.

### Worked example

The demo supplies 1,500 iron plates each cycle. At least 500 stay on site. Any unused iron goes to the factory. If furnaces are busy, selling iron avoids further processing. With spare capacity, compare returns for the same amount of raw material.

| Shipment | Export | Net credits | Copper received | Total copper |
|---|---|---:|---:|---:|
| 1 | 100 steel | 585 | 325 | 325 |
| 2 | 100 steel | 495 | 263 | 588 |
| 3 | 100 steel | 405 | 209 | 797 |
| 4 | 500 iron | 450 | 227 | 1,024 |

Iron already pays 45 ₡ more on shipment three. Sticking with steel for all four shipments misses the target. This demonstrates the incentive to switch cargo. The demo gives unused iron no opportunity cost, so maximum exports are too attractive. Measure factory downtime during in-game tests.

### Failure cases and saves

- A full import bay blocks purchases. Export revenue stays in the account. Charge only for items actually inserted.
- A disabled terminal skips the cycle. Removing one should cancel its orders, preserve the force balance and return its contents.
- Save the last settled cycle, balance, prices and queue order. Test reloads one tick before and immediately after settlement, two simultaneous players and building rotation.
- Before implementation, check inventory events, circuit access and blueprint behavior against the target game API. Benchmark 1, 100 and 1,000 terminals. Avoid scanning the surface each tick.

## B · Contracts and automation

Atlas Mining offers 600 ₡ for 100 steel plates every 15 minutes. Four deliveries earn a 300 ₡ completion bonus, bringing the maximum payout to 2,700 ₡ including freight. Missing a delivery forfeits that payment and the bonus. Later deadlines remain unchanged.

Allocate stock to the factory first, then the nearest contract deadline, then the spot market. Proposed circuit outputs include prices in hundredths, whole credits, seconds to departure and outstanding quantities. Inputs control enablement, volume and price limits. For example, sell steel at 5.50 ₡ or higher when stock exceeds 2,000 plates and the next delivery is covered.

## C · Where demand comes from

Atlas Mining consumes machinery and supplies ore to Axiom Foundry. The foundry supplies metals to Nova Electronics. A machinery shortage cuts ore output and drains metal inventories. Nova raises its bid. Players can sell metal at a premium or address the shortage by supplying machinery.

Replace fixed price steps with inventory, budget and consumption models. Start with three virtual companies and simulate aggregate flows. Keep a minimum level of outside demand and limited emergency supplies to prevent deadlock. Test an hour-long outage at one company and track recovery.

Potential credit sinks include freight, extra order slots and shipyard funding. Explore interplanetary routes and barter after basic trade is validated. The first version needs no external market server.
