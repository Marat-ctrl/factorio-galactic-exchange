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
    check(p.gui.relative.gx_exchange ~= nil, "GUI opens with terminal")
    local inv = e.get_inventory(defines.inventory.chest)
    check(#inv == 48, "48 slots")
    local a = {}
    local function trade(key) return market.trade(a, e, key)[1] end
    check(trade("copper")=="gx.empty", "zero balance cannot buy")
    inv.insert{name="steel-plate", count=19}
    inv.insert{name="steel-plate", count=20, quality="uncommon"}
    check(trade("steel")=="gx.short" and not a[f.index], "quality and minimum lot enforced")
    inv.insert{name="steel-plate", count=81}
    for i=1,5 do assert(trade("steel")=="gx.sold") end
    check(a[f.index]==58500 and inv.get_item_count{name="steel-plate",quality="uncommon"}==20, "five steel sales, uncommon preserved")
    check(trade("copper")=="gx.bought" and inv.get_item_count("copper-plate")==325 and a[f.index]==0, "325 copper delivered")
    inv.clear()
    inv.insert{name="iron-plate", count=100}
    check(trade("iron")=="gx.sold" and a[f.index]==9000, "iron sale")
    inv.insert{name="copper-plate", count=4800}
    check(trade("copper")=="gx.full" and a[f.index]==9000, "full inventory retains credits")
    inv.remove{name="copper-plate", count=3}
    check(trade("copper")=="gx.bought" and a[f.index]==8460, "partial fill charges only for three")
    p.opened = nil
    inv.clear()
  elseif event.tick == 614 then
    check(not p.gui.relative.gx_exchange, "panel closes")
    check(p.mine_entity(storage.e) and p.get_item_count(name)==1, "terminal recovered")
    script.finish_test(true)
  end
end)
