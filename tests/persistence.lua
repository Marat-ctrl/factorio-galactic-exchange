script.on_init(function()
  storage.accounts = {}
  local s = game.surfaces[1]
  s.request_to_generate_chunks({0,0},2)
  s.force_generate_chunk_requests()
  local pos=s.find_non_colliding_position("gx-trading-terminal",{30.5,30.5},64,1)
  local e=s.create_entity{name="gx-trading-terminal",position=pos,force="player"}
  storage.checkpoint=e
  e.insert{name="steel-plate",count=100}
  market.trade(storage.accounts,e,"steel")
  log("GX saved credits "..storage.accounts[e.force.index])
end)
script.on_event(defines.events.on_tick,function()
 local e=storage.checkpoint
 assert(e.valid and e.get_item_count("steel-plate")==80 and storage.accounts[e.force.index]==11700)
 market.trade(storage.accounts,e,"copper")
 assert(e.get_item_count("copper-plate")==65 and storage.accounts[e.force.index]==0)
 log("GX PASS reload: 80 steel, 117 credits converted into 65 copper")
 script.finish_test(true)
end)
