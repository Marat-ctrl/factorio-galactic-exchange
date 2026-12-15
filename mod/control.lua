local C=require("catalog")
local market = require("market")
local ui = require("ui")
local terminal = "gx-trading-terminal"
local function cancelUnavailableOrders()
  for index,b in pairs(storage.books) do
    local force=game.forces[index]
    if b.order and force and not market.allowed(b.order,force) then
      b.order=nil
      b.notice="Catalog changed. Order cancelled."
    end
  end
end

local function init()
  storage.books = storage.books or {}
  storage.views = storage.views or {}
  for index, balance in pairs(storage.accounts or {}) do
    storage.books[index] = storage.books[index] or market.new(balance)
  end
  storage.accounts=nil
  C.reset()
  for _,b in pairs(storage.books) do market.upgrade(b) end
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
  local win=p.gui.screen.gx_window
  if win then win.destroy() end
end
script.on_configuration_changed(function()
  init()
  cancelUnavailableOrders()
  for _,p in pairs(game.players) do close(p) end
end)

local function accessible(p,e)
  return e and e.valid and e.name==terminal and e.force==p.force and p.can_reach_entity(e)
end

local function open(p,e)
  if not accessible(p,e) then return end
  C.invalidate()
  p.opened=nil
  close(p)
  local frame=p.gui.screen.add{type="frame",name="gx_window",direction="vertical"}
  local list=C.for_force(p.force)
  local key=list["steel-plate"] and "steel-plate" or "iron-plate"
  local s={frame=frame,entity=e,key=key,tab="Market",amount=100,swap=true,buy=false,
    page=1,sort=1,query="",only=false,group=1,target="copper-plate"}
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
      local book=bookFor(p.force.index)
      refresh(s,book,remaining())
      if not redraw and s.tab=="Market" and game.tick%120==0 then
        local inv=s.entity.get_inventory(defines.inventory.chest)
        local contents=serpent.line(inv.get_contents())
        if contents~=s.lastContents then s.lastContents=contents;ui.list(s,book) end
      end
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
  if id=="search" or id=="clear" or id=="group" or id=="sort" or id=="only" or id=="prev" or id=="next" then
    if id=="search" then s.query=el.text
    elseif id=="clear" then s.query=""; s.search.text=""
    elseif id=="only" then s.only=el.state
    elseif id=="group" or id=="sort" then s[id]=el.selected_index end
    s.page=(id=="prev" and s.page-1) or (id=="next" and s.page+1) or 1
    ui.list(s,b)
    return
  elseif id=="lots" or id=="plus" or id=="minus" or id=="swap" or id=="amount" or id=="max" then
    local limit=C.get(s.key).limit
    if id=="swap" then s.swap=el.state
    elseif id=="amount" then
      local n=tonumber(el.text)
      s.invalid=not n or n<1 or n>limit or n%1~=0
      if not s.invalid then s.amount=n end
    else
      if id=="lots" then s.amount=el.slider_value
      elseif id=="max" then
        local inv=s.entity.get_inventory(defines.inventory.chest)
        s.amount=s.buy and math.min(math.floor(b.balance/market.price(b,s.key,true)),inv.get_insertable_count(s.key)) or market.stock(inv,s.key)
      else s.amount=s.amount+(id=="plus" and 1 or -1) end
      s.amount=math.max(1,math.min(limit,s.amount))
      s.invalid=false
      s.quantity.text=tostring(s.amount)
    end
    ui.refresh(s,b,remaining())
    return
  elseif id:sub(1,5)=="pick:" then
    local k=id:sub(6)
    if not C.for_force(p.force)[k] then return end
    s.key=k
    s.amount=C.get(k).stack
  elseif id=="buy" or id=="sell" then
    s.buy=id=="buy"
    if s.buy then s.amount=math.max(1,math.min(s.amount,math.floor(b.balance/market.price(b,s.key,true)))) end
  elseif id=="pin" then
    s.target=s.key
    s.swap=true
    s.buy=false
    s.query="";s.group=1;s.only=false;s.page=1
  elseif id=="Market" or id=="Orders" or id=="History" then s.tab=id
  elseif id=="queue" and not b.order and not s.invalid then
    local target=not s.buy and s.swap and s.target~=s.key and s.target or nil
    if market.queue(b,s.entity,s.key,s.amount,s.buy,target) then s.tab="Orders" end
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
script.on_event({defines.events.on_gui_click,defines.events.on_gui_value_changed,defines.events.on_gui_checked_state_changed,defines.events.on_gui_text_changed,defines.events.on_gui_selection_state_changed},function(event)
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
  C.invalidate()
  local dest=bookFor(event.destination.index)
  local src=storage.books[event.source_index]
  if src then
    dest.balance=dest.balance+src.balance
    storage.books[event.source_index]=nil
    update(event.destination.index,true)
  end
end)

local function catalogChanged()
  C.invalidate()
  cancelUnavailableOrders()
  for id,s in pairs(storage.views) do
    local list=C.for_force(game.get_player(id).force)
    if not list[s.key] then s.key="iron-plate";s.amount=100 end
    if not list[s.target] then s.target="copper-plate" end
    s.page=1
  end
  update(nil,true)
end
script.on_event({defines.events.on_research_finished,defines.events.on_research_reversed,defines.events.on_force_reset},catalogChanged)
script.on_event(defines.events.on_runtime_mod_setting_changed,function(e)
  if e.setting=="gx-catalog" then catalogChanged() end
end)
