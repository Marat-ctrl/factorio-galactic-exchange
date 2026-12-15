local market = require("market")
local ui = require("ui")
local terminal = "gx-trading-terminal"
local function init()
  storage.books = storage.books or {}
  storage.views = storage.views or {}
  for index, balance in pairs(storage.accounts or {}) do
    storage.books[index] = storage.books[index] or market.new(balance)
  end
  storage.accounts=nil
  storage.interval=script.level.level_name=="exchange-lab" and 15 or 300
end
script.on_init(init)

local function bookFor(index)
  if not storage.books[index] then storage.books[index]=market.new() end
  return storage.books[index]
end

local function remaining()
  return storage.interval - math.floor(game.tick/60)%storage.interval
end

local function close(p)
  local v=storage.views[p.index]
  storage.views[p.index]=nil
  if v and v.frame.valid then v.frame.destroy() end
  local old=p.gui.relative.gx_exchange
  if old then old.destroy() end
end
script.on_configuration_changed(function()
  init()
  for _,p in pairs(game.players) do close(p) end
end)

local function accessible(p,e)
  return e and e.valid and e.name==terminal and e.force==p.force and p.can_reach_entity(e)
end

local function open(p,e)
  if not accessible(p,e) then return end
  p.opened=nil
  close(p)
  local frame=p.gui.screen.add{type="frame",name="gx_window",direction="vertical"}
  local s={frame=frame,entity=e,key="steel",tab="Market",lots=5,swap=true}
  storage.views[p.index]=s
  ui.draw(s,bookFor(p.force.index),remaining())
  frame.force_auto_center()
  p.opened=frame
end

local function update(index,redraw)
  for id,s in pairs(storage.views) do
    local p=game.get_player(id)
    if not p then storage.views[id]=nil
    elseif not s.frame.valid or not accessible(p,s.entity) then close(p)
    elseif not index or p.force.index==index then
      local refresh=redraw and ui.draw or ui.refresh
      refresh(s,bookFor(p.force.index),remaining())
    end
  end
end

script.on_event(defines.events.on_gui_opened,function(event)
  local p=game.get_player(event.player_index)
  if not accessible(p,event.entity) then return end
  if storage.inventory_view==p.index then
    p.gui.relative.add{type="button",name="gx_exchange",caption={"gx.open"},style="green_button",
      anchor={gui=defines.relative_gui_type.container_gui,position=defines.relative_gui_position.right,name=terminal}}
  else
    open(p,event.entity)
  end
end)
script.on_event(defines.events.on_gui_closed,function(event)
  local p=game.get_player(event.player_index)
  local s=storage.views[p.index]
  if s and event.element==s.frame then close(p)
  elseif event.gui_type==defines.gui_type.entity and p.gui.relative.gx_exchange then
    p.gui.relative.gx_exchange.destroy()
  end
end)

local function input(event)
  local el=event.element
  if not (el and el.valid) then return end
  local p=game.get_player(event.player_index)
  if el==p.gui.relative.gx_exchange then open(p,p.opened); return end
  local s=storage.views[p.index]
  if not s or not s.frame.valid or p.opened~=s.frame then return end
  local id=el.tags.gx
  if not id or el.get_mod()~=script.mod_name then return end
  if not accessible(p,s.entity) or id=="close" then close(p); return end
  if id=="inventory" then
    local e=s.entity
    close(p)
    storage.inventory_view=p.index
    p.opened=e
    storage.inventory_view=nil
    return
  end
  local index=p.force.index
  local b=bookFor(index)
  if id=="lots" or id=="plus" or id=="minus" or id=="swap" then
    if id=="swap" then s.swap=el.state
    elseif id=="lots" then s.lots=el.slider_value
    else s.lots=math.min(market.goods[s.key].limit,math.max(1,s.lots+(id=="plus" and 1 or -1))) end
    ui.refresh(s,b,remaining())
    return
  elseif market.goods[id] then
    s.key=id
    s.lots=id=="copper" and math.min(1000,math.max(1,math.floor(b.balance/b.prices.copper))) or 5
  elseif id=="Market" or id=="Orders" or id=="History" then s.tab=id
  elseif id=="queue" and not b.order then
    if s.key=="copper" and s.lots*b.prices.copper>b.balance then return end
    if market.queue(b,s.entity,s.key,s.lots,s.swap) then s.tab="Orders" end
    update(index,true)
    return
  elseif (id=="cancel" or id=="pause") and b.order then
    if id=="cancel" then b.order=nil; b.notice="Order cancelled."
    else b.order.paused=not b.order.paused end
    update(index,true)
    return
  end
  ui.draw(s,b,remaining())
end
script.on_event({defines.events.on_gui_click,defines.events.on_gui_value_changed,defines.events.on_gui_checked_state_changed},function(event)
  local el=event.element
  if not el or not el.valid then return end
  if event.name==defines.events.on_gui_click and el.type~="button" and el.type~="sprite-button" then return end
  input(event)
end)

script.on_nth_tick(60,function(event)
  local depart=event.tick>0 and event.tick%(60*storage.interval)==0
  local changed=false
  for index,b in pairs(storage.books) do
    if b.order and not b.order.entity.valid then b.order=nil; b.notice="Terminal removed. Order cancelled."; changed=true end
    if depart then market.depart(b,index) end
  end
  update(nil,depart or changed)
end)
script.on_event({defines.events.on_player_changed_force,defines.events.on_player_left_game,defines.events.on_player_died},function(event)
  close(game.get_player(event.player_index))
end)
script.on_event(defines.events.on_forces_merged,function(event)
  local dest=bookFor(event.destination.index)
  local src=storage.books[event.source_index]
  if src then
    dest.balance=dest.balance+src.balance
    storage.books[event.source_index]=nil
    update(event.destination.index,true)
  end
end)
