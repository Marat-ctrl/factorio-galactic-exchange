-- Quote and cash values are integer hundredths of a credit.
local M = {}
M.goods = {
  iron = {name="iron-plate", label="Iron plate", lot=100, limit=10},
  steel = {name="steel-plate", label="Steel plate", lot=20, limit=10},
  copper = {name="copper-plate", label="Copper plate", lot=1, limit=1000}
}
function M.money(v)
  return string.format("%.2f", v / 100)
end

function M.new(balance)
  local opening = {iron=100, steel=650, copper=180}
  return {balance=balance or 0, prices=opening, series={opening}, history={}, cycle=0}
end

function M.quote(book, key, lots, swap)
  local amount = M.goods[key].lot * lots
  local gross = amount * book.prices[key]
  local buy = key == "copper"
  local fee = buy and 0 or math.floor(gross / 10)
  local copper = buy and amount or (swap and math.floor((gross-fee)/book.prices.copper) or 0)
  return {amount=amount, gross=gross, fee=fee, copper=copper,
          net=(buy and 0 or gross-fee) - copper * book.prices.copper}
end

function M.queue(book, entity, key, lots, swap)
  local g = M.goods[key]
  if book.order or not g or lots%1 ~= 0 or lots < 1 or lots > g.limit then return false end
  book.order = {entity=entity, key=key, lots=lots, swap=swap and key~="copper"}
  return true
end

local function settle(book, team)
  local order = book.order
  if not order then return end
  local e, key = order.entity, order.key
  if not e.valid or e.force.index ~= team then
    book.order = nil
    book.notice = "Terminal gone. Order cancelled."
    return
  end
  if order.paused then return end
  local inv = e.get_inventory(defines.inventory.chest)
  local spec = M.goods[key]
  local quote = M.quote(book, key, order.lots, order.swap)
  local sale = key ~= "copper"
  local amount = sale and quote.amount or 0
  local income = sale and (quote.gross - quote.fee) or 0
  if sale then
    local item = {name=spec.name, quality="normal"}
    if inv.get_item_count(item) < amount then
      order.reason = "Waiting for "..amount.." normal "..spec.name.." items."
      return
    end
    item.count = amount
    local taken = inv.remove(item)
    if taken ~= amount then
      if taken > 0 then inv.insert{name=spec.name, count=taken} end
      order.reason = "Cargo unavailable. Retrying next departure."
      return
    end
  elseif book.balance < book.prices.copper then
    order.reason = "Insufficient credits. Cancel and sell cargo first."
    return
  end
  local requested = quote.copper
  local affordable = math.floor((book.balance + income)/book.prices.copper)
  local added = 0
  if requested > 0 then
    added = inv.insert{name="copper-plate", quality="normal", count=math.min(affordable, requested)}
  end
  if not sale and added == 0 then
    order.reason = "Inventory full. Clear space before departure."
    return
  end
  local delta = income - added * book.prices.copper
  book.balance = book.balance + delta
  local record = {tick=game.tick, cycle=book.cycle, key=key, amount=amount,
    price=book.prices[key], fee=quote.fee, copper=added, cost=book.prices.copper,
    delta=delta, balance=book.balance, unit=e.unit_number, partial=added<requested}
  table.insert(book.history,1,record)
  book.history[51]=nil
  book.notice = record.partial and "Partial delivery. Unspent credits retained." or "Shipment settled."
  book.order=nil
  return record
end

function M.depart(book, team)
  book.cycle = book.cycle + 1
  local result = settle(book, team)
  local old = book.prices
  local iron = result and result.key=="iron" and result.amount or 0
  local steel = result and result.key=="steel" and result.amount or 0
  local copper = result and result.copper or 0
  book.prices = {
    iron = math.max(50,math.min(100,old.iron + (iron>0 and -3*(iron/100) or 5))),
    steel = math.max(325,math.min(650,old.steel + (steel>0 and -20*(steel/20) or 33))),
    copper = math.max(180,math.min(300,old.copper + math.ceil(copper/25)-5))
  }
  table.insert(book.series,book.prices)
  if #book.series>12 then table.remove(book.series,1) end
  return result
end
return M
