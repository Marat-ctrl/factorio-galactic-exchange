-- This sandbox is opt-in. It never grants items in a normal game.
script.on_event(defines.events.on_player_created, function(event)
  local p = game.get_player(event.player_index)
  local surface = p.surface
  if not storage.terminal then
    surface.always_day = true
    local pos = surface.find_non_colliding_position("gx-trading-terminal", {0.5, 0.5}, 64, 1)
    if not pos then error("No room for the test terminal") end
    local e = surface.create_entity{name = "gx-trading-terminal", position = pos, force = p.force}
    storage.terminal = e
    e.insert{name = "steel-plate", count = 100}
    e.insert{name = "iron-plate", count = 500}
    p.force.technologies["gx-orbital-trade"].researched = true
  end
  local e = storage.terminal
  if not e.valid then return end
  local point = surface.find_non_colliding_position("character", {e.position.x, e.position.y + 4}, 12, 0.5)
  if point then p.teleport(point, surface) end
  p.insert{name = "gx-trading-terminal", count = 1}
  p.opened = e
  p.print({"gx.welcome"})
end)
