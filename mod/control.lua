local market = require("market")
local terminal = "gx-trading-terminal"
local panel = "gx_exchange"

script.on_init(function()
  storage.accounts = {}
end)

local function update(player)
  local frame = player.gui.relative[panel]
  if not frame then return end
  local credit = storage.accounts[player.force.index] or 0
  frame.header.gx_balance.caption = {"gx.balance", market.money(credit)}
  frame.copper.caption = {"gx.copper", market.affordable(credit)}
  frame.copper.enabled = market.affordable(credit) > 0
end

local function close(player)
  local frame = player.gui.relative[panel]
  if frame then frame.destroy() end
end

script.on_event(defines.events.on_gui_opened, function(event)
  local entity = event.entity
  if not (entity and entity.valid and entity.name == terminal) then return end
  local player = game.get_player(event.player_index)
  close(player)
  if entity.force ~= player.force then return end
  local frame = player.gui.relative.add{
    type = "frame", name = panel, caption = {"gx.title"}, direction = "vertical",
    anchor = {gui = defines.relative_gui_type.container_gui,
              position = defines.relative_gui_position.right, name = terminal},
    tags = {unit = entity.unit_number}
  }
  frame.style.width = 300
  local header = frame.add{type = "flow", name = "header"}
  header.style.vertical_align = "center"
  local coin = header.add{type = "sprite", sprite = "gx-credit"}
  coin.style.size = 28
  coin.style.stretch_image_to_widget_size = true
  header.add{type = "label", name = "gx_balance", style = "bold_label"}
  frame.add{type = "line"}
  frame.add{type = "label", caption = {"gx.sell"}}
  for _, action in ipairs({"iron", "steel", "copper"}) do
    if action == "copper" then
      frame.add{type = "line"}
      frame.add{type = "label", caption = {"gx.buy"}}
    end
    local button = frame.add{type = "button", name = action, caption = {"gx." .. action}}
    button.style.horizontally_stretchable = true
  end
  frame.add{type = "line"}
  local status = frame.add{type = "label", name = "gx_status", caption = {"gx.hint"}}
  status.style.single_line = false
  status.style.maximal_width = 264
  update(player)
end)

script.on_event(defines.events.on_gui_click, function(event)
  local element = event.element
  if not (element and element.valid and element.type == "button") then return end
  local player = game.get_player(event.player_index)
  local frame = player.gui.relative[panel]
  if not frame or element.parent ~= frame then return end
  if player.opened_gui_type ~= defines.gui_type.entity then return end
  local entity = player.opened
  if not (entity and entity.valid and entity.name == terminal
      and entity.unit_number == frame.tags.unit and entity.force == player.force
      and player.can_reach_entity(entity)) then
    frame.gx_status.caption = {"gx.unavailable"}
    return
  end
  frame.gx_status.caption = market.trade(storage.accounts, entity, element.name)
  for _, viewer in pairs(player.force.connected_players) do update(viewer) end
end)

script.on_event(defines.events.on_gui_closed, function(event)
  if event.gui_type == defines.gui_type.entity then close(game.get_player(event.player_index)) end
end)

script.on_event(defines.events.on_player_changed_force, function(event)
  close(game.get_player(event.player_index))
end)

script.on_event(defines.events.on_forces_merged, function(event)
  local accounts = storage.accounts
  local dest = event.destination.index
  accounts[dest] = (accounts[dest] or 0) + (accounts[event.source_index] or 0)
  accounts[event.source_index] = nil
  for _, player in pairs(event.destination.connected_players) do update(player) end
end)
