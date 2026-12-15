-- Cash and quotes use integer hundredths of a credit.
local C=require("catalog")
local M={}
local iron,steel,copper="iron-plate","steel-plate","copper-plate"
local legacy={iron=iron,steel=steel,copper=copper}
function M.money(v) return string.format("%.2f",v/100) end
function M.new(balance)
  local opening={[iron]=100,[steel]=650,[copper]=180}
  return {version=3,balance=balance or 0,prices=opening,series={opening},history={},cycle=0}
end
function M.upgrade(b)
  if b.version==3 then return end
  for _,q in pairs(b.series) do
    for old,k in pairs(legacy) do if q[old] then q[k]=q[old];q[old]=nil end end
  end
  b.prices=b.series[#b.series]
  if b.order then
    local o=b.order
    o.amount=o.lots*({steel=20,iron=100,copper=1})[o.key]
    o.buy=o.key=="copper"
    o.target=o.swap and copper or nil
    o.key=legacy[o.key]
  end
  for _,r in pairs(b.history) do
    r.key=legacy[r.key]
    r.received=r.copper
    r.target=r.copper>0 and copper or nil
  end
  b.version=3
end
function M.price(b,key,buy)
  local base=C.get(key).base
  local q=b.prices[key] or base
  -- Keep the reverse side at reference price to prevent trading against one's own order.
  return buy and math.max(q,base) or math.min(q,base)
end
function M.quote(b,key,amount,buy,target)
  local gross=M.price(b,key,buy)*amount
  local fee=buy and 0 or math.ceil(gross/10)
  local received=buy and amount or (target and math.floor((gross-fee)/M.price(b,target,true)) or 0)
  return {gross=gross,fee=fee,received=received,
          net=buy and -gross or gross-fee-(target and received*M.price(b,target,true) or 0)}
end
function M.allowed(o,force)
  local list=C.for_force(force)
  return list[o.key] and (not o.target or list[o.target])
end
function M.queue(b,e,key,amount,buy,target)
  local g=C.get(key)
  if b.order or not g or amount%1~=0 or amount<1 or amount>g.limit then return false end
  local o={entity=e,key=key,amount=amount,buy=buy or false,target=target}
  if not M.allowed(o,e.force) or target==key or (buy and target) then return false end
  if buy and b.balance<amount*M.price(b,key,true) then return false end
  b.order=o
  return true
end

-- Inspect the exact slots first so selling an empty suit cannot consume an
-- equipped one in a different slot. Never sell upgraded or damaged stacks.
local function eligible(stack,key)
  if not stack.valid_for_read or stack.name~=key or stack.quality.name~="normal" or stack.health<1 then return false end
  if stack.grid and #stack.grid.equipment>0 then return false end
  if stack.is_item_with_entity_data and stack.entity_label and stack.entity_label~="" then return false end
  return true
end
local function take(inv,key,wanted)
  local n,slots=0,{}
  for i=1,#inv do
    local stack=inv[i]
    if eligible(stack,key) then
      n=n+stack.count
      slots[#slots+1]=i
      if wanted and n>=wanted then break end
    end
  end
  if not wanted or n<wanted then return n end
  for _,i in ipairs(slots) do
    local stack=inv[i]
    local used=math.min(wanted,stack.count)
    if used==stack.count then stack.clear() else stack.count=stack.count-used end
    wanted=wanted-used
    if wanted==0 then break end
  end
  return n
end
function M.stock(inv,key) return take(inv,key) end
local function settle(b,team)
  local o=b.order
  if not o then return end
  local e=o.entity
  if not e.valid or e.force.index~=team or not M.allowed(o,e.force) then
    b.order=nil
    b.notice="Order cancelled. Terminal or item unavailable."
    return
  end
  if o.paused then return end
  local inv=e.get_inventory(defines.inventory.chest)
  local q=M.quote(b,o.key,o.amount,o.buy,o.target)
  local income=o.buy and 0 or q.gross-q.fee
  local target=o.buy and o.key or o.target
  local price=target and M.price(b,target,true) or 0
  if o.buy and b.balance<price then
    o.reason="Insufficient credits. Cancel the order to sell cargo."
    return
  end
  if not o.buy and take(inv,o.key,o.amount)<o.amount then
    o.reason="Waiting for "..o.amount.." eligible items in the terminal."
    return
  end
  local added=0
  if q.received>0 then
    local requested=math.min(q.received,math.floor((b.balance+income)/price),2147483647)
    added=inv.insert{name=target,quality="normal",count=requested}
  end
  if o.buy and added==0 then
    o.reason="Inventory full. Clear space before departure."
    return
  end
  local delta=income-added*price
  b.balance=b.balance+delta
  local r={tick=game.tick,cycle=b.cycle,key=o.key,amount=o.buy and 0 or o.amount,
    price=M.price(b,o.key,o.buy),fee=q.fee,target=target,received=added,cost=price,
    delta=delta,balance=b.balance,unit=e.unit_number,partial=added<q.received}
  table.insert(b.history,1,r)
  b.history[51]=nil
  b.notice=r.partial and "Partial delivery. Unspent credits retained." or "Shipment settled."
  b.order=nil
  return r
end

function M.depart(b,team)
  b.cycle=b.cycle+1
  local r=settle(b,team)
  local nextPrices={}
  -- Existing plate market only. All other items use fixed reference prices.
  for _,k in ipairs({iron,steel,copper}) do
    local sold=r and r.key==k and r.amount or 0
    local bought=r and r.target==k and r.received or 0
    local current=b.prices[k]
    local base=C.get(k).base
    local recovery=k==iron and 5 or k==steel and 33 or 5
    local step=k==iron and 0.03 or k==steel and 1 or 0.04
    if sold>0 and k~=copper then current=current-math.ceil(sold*step)
    elseif bought>0 and k==copper then current=current+math.max(0,math.ceil(bought*step)-recovery)
    elseif current<base then current=math.min(base,current+recovery)
    else current=math.max(base,current-recovery) end
    nextPrices[k]=math.max(math.floor(base/2),math.min(k==copper and 300 or math.floor(base*1.5),current))
  end
  b.prices=nextPrices
  table.insert(b.series,b.prices)
  if #b.series>12 then table.remove(b.series,1) end
  return r
end
return M
