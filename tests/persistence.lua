-- Test build only. Seed a paid sale and a pending purchase before the save.
script.on_init(function()
  init()
  local s=game.surfaces[1]
  s.request_to_generate_chunks({0,0},2)
  s.force_generate_chunk_requests()
  local pos=s.find_non_colliding_position(terminal,{30.5,30.5},64,1)
  local e=s.create_entity{name=terminal,position=pos,force="player"}
  storage.checkpoint=e
  e.insert{name="steel-plate",count=100}
  e.force.research_all_technologies()
  C.invalidate()
  local b=bookFor(e.force.index)
  assert(market.queue(b,e,"steel-plate",20,false))
  market.depart(b,e.force.index)
  assert(market.queue(b,e,"copper-plate",65,true))
end)
script.on_event(defines.events.on_tick,function()
  local e=storage.checkpoint
  local b=bookFor(e.force.index)
  assert(e.valid and e.get_item_count("steel-plate")==80 and b.balance==11700)
  assert(#b.history==1 and b.prices["steel-plate"]==630 and b.order.entity==e)
  market.depart(b,e.force.index)
  market.depart(b,e.force.index)
  assert(e.get_item_count("copper-plate")==65 and b.balance==0 and #b.history==2 and not b.order)
  log("GX PASS reload: price, credits, history and pending import restored. Exactly one delivery.")
  script.finish_test(true)
end)
