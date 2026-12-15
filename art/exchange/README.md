# Galactic Exchange · Terminal UI

![Market concept](source/market.png)

Design proposal for phase A. The image is an ImageGen mockup. Implement the controls as live widgets. Keep the factory visible around the window. Closing the window keeps queued orders intact.

## Market

Select a row to change the chart and order editor together. Use fixed Sell or Buy labels in phase A despite the dropdown arrows in the sketch. Show the unit price in credits and the last 12 settled prices. Show “No trades yet” before the first settlement. Keep the current quote distinct from history.

The quantity step is 100 iron or 20 steel, with up to ten lots. Copper orders use single plates. Show available cargo and receiving space next to the quantity. Buying with sale proceeds uses this shipment’s net revenue only. At 6.50 per steel plate, 100 plates yield 585 credits after freight, enough for 325 copper at 1.80. Leave unspent proceeds on the account. The browser demo also spends the existing balance.

Queue shipment creates a one-time order. Disable repeated submission and show “Queued · View orders”. No items or credits move until settlement. Provide an optional minimum sale price and maximum buy price. Recheck both at departure.

## Orders

Show the next departure, terminal, cargo, amount, price limit and status. Allow edit, pause and cancel until processing starts. Use text alongside each status icon. If the terminal is offline, cargo is short or prices cross a limit, keep the unfilled order queued and explain why. If the import bay fills after a sale, retain the unused credits and report the partial delivery. Never repeat the completed sale.

## History

List newest settlements first. Each row shows game time, terminal, quantity, unit quote, freight and balance change. Expand a shipment to see linked copper purchases and any skipped quantities. Filter by commodity or outcome. No orders can be submitted from this view.

## Artwork

![Icon preview](preview.png)

64, 128 and 256 contain matching transparent PNGs. The first row covers credit, terminal, cargo and commodity artwork. The second covers trade direction, orders and pricing. The last covers timing and status. Prefer native item icons in the game when displaying existing items.

![South-facing trading terminal](terminal-south.png)

The terminal-south.png file is a static 360 px test export. Teal output on the left, orange input on the right. source/clean.png is the corrected master. source/terminal.png is an earlier sketch with clipped smoke and inconsistent arrows. Do not use it as an animation frame. The other source files contain the market concept and original icon sheets.

Pending in-game validation: footprint, scale, shadows, rotation, night lighting and moving parts. This pack contains artwork and design notes only.
