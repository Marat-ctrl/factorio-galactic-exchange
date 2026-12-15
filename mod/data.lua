local name = "gx-trading-terminal"
local art = "__galactic-exchange__/graphics/"
local icon = art .. "terminal.png"

local terminal = table.deepcopy(data.raw.container["steel-chest"])
terminal.name = name
terminal.icon = icon
terminal.minable = {mining_time = 1, result = name}
terminal.max_health = 1000
terminal.collision_box = {{-2.35, -2.35}, {2.35, 2.35}}
terminal.selection_box = {{-2.5, -2.5}, {2.5, 2.5}}
terminal.surface_conditions = {{property = "pressure", min = 1000, max = 1000}}
terminal.fast_replaceable_group = nil
terminal.next_upgrade = nil
terminal.water_reflection = nil
terminal.corpse = nil
terminal.inventory_size = 48
terminal.picture = {
  filename = art .. "terminal-south.png",
  width = 360, height = 360, scale = 0.5,
  shift = util.by_pixel(0, -4)
}

data:extend({
  terminal,
  {
    type = "item", name = name, icon = icon, icon_size = 64,
    subgroup = "storage", order = "z[gx-trading-terminal]",
    place_result = name, stack_size = 10, weight = 100 * kg
  },
  {
    type = "recipe", name = name, enabled = false, energy_required = 10,
    ingredients = {
      {type = "item", name = "steel-plate", amount = 50},
      {type = "item", name = "advanced-circuit", amount = 20},
      {type = "item", name = "processing-unit", amount = 5},
      {type = "item", name = "steel-chest", amount = 2}
    },
    results = {{type = "item", name = name, amount = 1}}
  },
  {
    type = "technology", name = "gx-orbital-trade",
    icon = art .. "orbital-trade.png", icon_size = 256,
    prerequisites = {"space-science-pack", "processing-unit"},
    effects = {{type = "unlock-recipe", recipe = name}},
    unit = {count = 100, time = 30, ingredients = {
      {"automation-science-pack", 1}, {"logistic-science-pack", 1},
      {"chemical-science-pack", 1}, {"space-science-pack", 1}
    }},
    order = "z[gx-orbital-trade]"
  },
  {type = "sprite", name = "gx-credit", filename = art .. "credit.png", size = 64, flags = {"gui-icon"}}
})
