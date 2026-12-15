-- Append to a disposable copy of the mod only. Run alongside gx-test.
local function find(node,id)
  if node.tags.gx==id then return node end
  for _,child in pairs(node.children) do
    local match=find(child,id)
    if match then return match end
  end
end
local function press(p,id)
  local el=assert(find(p.gui.screen.gx_window,id),id)
  assert(el.enabled,id)
  script.get_event_handler(defines.events.on_gui_click){name=defines.events.on_gui_click,element=el,player_index=p.index}
end
script.on_nth_tick(611,function()
  if game.tick~=611 then return end
  local p=game.get_player(1)
  local b=storage.books[p.force.index]
  local s=storage.views[p.index]
  local inv=s.entity.get_inventory(defines.inventory.chest)
  inv.insert{name="steel-plate",count=100}
  local function change(id,value)
    local el=assert(find(p.gui.screen.gx_window,id),id)
    local event
    if el.type=="textfield" then el.text=value;event=defines.events.on_gui_text_changed
    elseif el.type=="drop-down" then el.selected_index=value;event=defines.events.on_gui_selection_state_changed
    else el.state=value;event=defines.events.on_gui_checked_state_changed end
    script.get_event_handler(event){name=event,element=el,player_index=p.index}
  end
  change("search","blue circuit")
  press(p,"pick:processing-unit")
  press(p,"buy")
  press(p,"pin")
  assert(s.target=="processing-unit" and not s.buy)
  press(p,"next")
  assert(s.page==2)
  change("sort",3)
  change("group",2)
  change("group",1)
  change("sort",1)
  change("search","copper plate")
  press(p,"pick:copper-plate")
  press(p,"buy")
  press(p,"pin")
  change("search","iron plate")
  press(p,"pick:iron-plate")
  press(p,"plus")
  assert(s.key=="iron-plate" and s.amount==101)
  press(p,"clear")
  change("only",true)
  press(p,"pick:steel-plate")
  change("amount","0")
  assert(not s.submit.enabled)
  change("amount","100")
  press(p,"minus")
  assert(s.amount==99)
  press(p,"plus")
  press(p,"queue")
  assert(b.order and s.tab=="Orders" and inv.get_item_count("steel-plate")==100)
  press(p,"pause")
  assert(b.order.paused)
  press(p,"cancel")
  assert(not b.order)
  press(p,"Market")
  press(p,"queue")
  market.depart(b,p.force.index)
  press(p,"History")
  assert(s.tab=="History" and #b.history==1 and inv.get_item_count("copper-plate")==325)
  press(p,"Market")
  press(p,"inventory")
  assert(p.opened.name=="gx-trading-terminal" and p.gui.relative.gx_exchange)
  local button=p.gui.relative.gx_exchange
  script.get_event_handler(defines.events.on_gui_click){name=defines.events.on_gui_click,element=button,player_index=p.index}
  assert(p.gui.screen.gx_window)
  inv.clear()
  log("GX PASS: actual GUI event handler, tabs, queue, pause, cancel, settlement, inventory, reopen")
end)

-- Only the setting's owning mod can switch modes in a running test.
script.on_nth_tick(2,function()
  if game.tick~=2 then return end
  local f=game.get_player(1).force
  assert(not C.for_force(f)["processing-unit"])
  settings.global["gx-catalog"]={value="all"}
  assert(C.for_force(f)["processing-unit"] and C.for_force(f)["holmium-ore"])
  settings.global["gx-catalog"]={value="research"}
  assert(not C.for_force(f)["processing-unit"])
  log("GX PASS: switching to all items and back before research")
end)
