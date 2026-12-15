-- All amounts are in hundredths of one credit. Only normal quality is traded.
local market = {}
local exports = {
  iron = {name = "iron-plate", count = 100, payout = 9000},
  steel = {name = "steel-plate", count = 20, payout = 11700}
}
local copper_price = 180

function market.money(value)
  return string.format("%d.%02d", math.floor(value / 100), value % 100)
end

function market.affordable(balance)
  return math.floor(balance / copper_price)
end

function market.trade(accounts, entity, action)
  local team = entity.force.index
  local balance = accounts[team] or 0
  local inv = entity.get_inventory(defines.inventory.chest)
  local lot = exports[action]
  if lot then
    local item = {name = lot.name, quality = "normal"}
    local label = {"item-name." .. lot.name}
    if inv.get_item_count(item) < lot.count then
      return {"gx.short", lot.count, label}
    end
    item.count = lot.count
    local removed = inv.remove(item)
    if removed ~= lot.count then
      if removed > 0 then
        inv.insert{name = lot.name, quality = "normal", count = removed}
      end
      return {"gx.short", lot.count, label}
    end
    accounts[team] = balance + lot.payout
    return {"gx.sold", lot.count, label, market.money(lot.payout)}
  end
  if action == "copper" then
    local count = market.affordable(balance)
    if count == 0 then return {"gx.empty"} end
    local capacity = inv.get_insertable_count{name = "copper-plate", quality = "normal"}
    if capacity == 0 then return {"gx.full"} end
    local added = inv.insert{name = "copper-plate", quality = "normal", count = math.min(count, capacity)}
    if added == 0 then return {"gx.full"} end
    accounts[team] = balance - added * copper_price
    return {"gx.bought", added}
  end
end

return market
