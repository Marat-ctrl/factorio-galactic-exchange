-- Append only to the unpacked test copy of control.lua, alongside the gx-test scenario.

script.on_nth_tick(611, function()
  if game.tick ~= 611 then return end
  local p = game.get_player(1)
  local frame = p.gui.relative.gx_exchange
  local inv = p.opened.get_inventory(defines.inventory.chest)
  local click = script.get_event_handler(defines.events.on_gui_click)
  inv.insert{name="steel-plate",count=100}
  for i=1,5 do click{element=frame.steel,player_index=1} end
  assert(frame.copper.enabled and storage.accounts[p.force.index]==58500, "UI sale failed")
  click{element=frame.copper,player_index=1}
  assert(inv.get_item_count("copper-plate")==325 and storage.accounts[p.force.index]==0, "UI buy failed")
  inv.clear()
  log("GX PASS: actual GUI event handler sold 100 steel and bought 325 copper")
end)
