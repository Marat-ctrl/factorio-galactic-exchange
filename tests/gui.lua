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
  press(p,"iron")
  press(p,"plus")
  assert(s.key=="iron" and s.lots==6)
  press(p,"steel")
  press(p,"minus")
  assert(s.lots==4)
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
