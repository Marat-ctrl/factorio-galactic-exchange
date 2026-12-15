local market = require("__galactic-exchange__.market")
local name = "gx-trading-terminal"
local tech = "gx-orbital-trade"
local function check(condition, message)
  assert(condition, message)
  log("GX PASS: " .. message)
end

script.on_event(defines.events.on_tick, function(event)
  local p = game.get_player(1)
  local f = p.force
  if event.tick == 1 then
    check(p.character ~= nil, "player has a character")
    check(not f.recipes[name].enabled, "locked at start")
    local t = f.technologies[tech]
    check(t.prerequisites["space-science-pack"] ~= nil, "space science prerequisite")
    t.researched = true
    check(f.recipes[name].enabled, "unlocks recipe")
    for _, ingredient in pairs(f.recipes[name].ingredients) do
      p.insert{name = ingredient.name, count = ingredient.amount}
    end
    check(p.get_craftable_count(name) >= 1, "craftable with listed ingredients")
    check(p.begin_crafting{recipe = name, count = 1} == 1, "crafting started")
  elseif event.tick == 610 then
    check(p.get_item_count(name) == 1, "crafting completed")
    local s = p.surface
    local pos = s.find_non_colliding_position(name, {0.5, 0.5}, 64, 1)
    check(pos and s.can_place_entity{name=name, position=pos, force=f}, "valid on Nauvis")
    p.teleport(s.find_non_colliding_position("character", {pos.x, pos.y+4}, 12, 0.5))
    local e = s.create_entity{name=name, position=pos, force=f}
    p.remove_item{name=name, count=1}
    storage.e = e
    check(e.prototype.tile_width == 5 and e.prototype.tile_height == 5, "5x5 footprint")
    check(p.can_reach_entity(e), "in trading range")
    p.opened = e
  elseif event.tick == 612 then
    local e = storage.e
    check(p.gui.screen.gx_window ~= nil, "GUI opens with terminal")
    local inv = e.get_inventory(defines.inventory.chest)
    check(#inv == 48, "48 slots")
    local team=f.index
    local b=market.new()
    local function send(key,n,swap)
      assert(market.queue(b,e,key,n,swap))
      return market.depart(b,team)
    end
    check(not market.queue(b,e,"steel",11,true) and not market.queue(b,e,"iron",1.5,true),"reject invalid lots")
    check(not send("copper",1) and b.balance==0,"no unfunded imports")
    b.order=nil
    inv.insert{name="steel-plate",count=19}
    inv.insert{name="steel-plate",count=20,quality="uncommon"}
    check(not send("steel",1) and b.order and b.balance==0,"quality and minimum lot enforced")
    check(not market.queue(b,e,"iron",1),"no double booking")
    inv.insert{name="steel-plate",count=81}
    b.order.paused=true
    check(not market.depart(b,team) and b.balance==0,"pause preserves cargo")
    b.order=nil
    local result=send("steel",5,true)
    check(result.copper==325 and b.balance==0 and inv.get_item_count("copper-plate")==325,"linked copper import")
    check(inv.get_item_count{name="steel-plate",quality="uncommon"}==20,"uncommon preserved")
    check(b.prices.steel==550 and b.prices.copper==188,"supply impacts steel and copper prices")
    market.depart(b,team)
    check(#b.history==1 and b.prices.steel==583 and b.prices.copper==183,"recovery without duplicate settlement")
    inv.clear()
    inv.insert{name="iron-plate",count=100}
    check(send("iron",1,false).delta==9000 and b.balance==9000,"sell without buying")
    inv.insert{name="copper-plate",count=4800}
    check(not send("copper",50) and b.balance==9000 and b.order,"full inventory retains credits")
    inv.remove{name="copper-plate",count=3}
    check(market.depart(b,team).copper==3 and b.balance==8460 and not b.order,"partial fill billed once")
    inv.clear()
    b=market.new()
    for i=1,55 do
      inv.clear()
      inv.insert{name="steel-plate",count=200}
      assert(send("steel",10,true))
    end
    check(#b.series==12 and #b.history==50 and b.prices.steel==325 and b.prices.copper==300,"bounded history and prices")
    inv.clear()
    p.opened=nil
  elseif event.tick==614 then
    check(not p.gui.screen.gx_window,"panel closes")
    check(p.mine_entity(storage.e) and p.get_item_count(name)==1,"terminal recovered")
    script.finish_test(true)
  end
end)
