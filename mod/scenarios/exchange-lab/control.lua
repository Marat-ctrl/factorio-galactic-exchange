-- Optional lab only. Ordinary saves receive no starter inventory or terrain edits.
local function yard(surface,force)
  surface.request_to_generate_chunks({0,0},2)
  surface.force_generate_chunk_requests()
  for _,e in pairs(surface.find_entities_filtered{area={{-16,-9},{17,10}},type={"tree","simple-entity","resource","cliff","fish"}}) do
    if e.valid then e.destroy() end
  end
  local tiles={}
  for x=-15,15 do for y=-8,8 do
    local stripe=(math.abs(x)==3 and math.abs(y)<4) or math.abs(y)==7
    tiles[#tiles+1]={name=stripe and "hazard-concrete-left" or "concrete",position={x,y}}
  end end
  surface.set_tiles(tiles,true,false,true)
  local function place(name,x,y,dir)
    return surface.create_entity{name=name,force=force,position={x+0.5,y+0.5},direction=dir}
  end
  for _,side in ipairs({-1,1}) do
    for _,y in ipairs({-4,2}) do
      for x=4,14 do
        local belt=place("transport-belt",side*x,y+2,side>0 and defines.direction.east or defines.direction.west)
        local cargo=y<0 and "iron-plate" or "copper-plate"
        for lane=1,2 do
          local line=belt.get_transport_line(lane)
          for _,offset in ipairs({0.05,0.34,0.63}) do line.insert_at(offset,{name=cargo,count=1}) end
        end
      end
      for _,x in ipairs({5,8,11,14}) do
        local furnace=place("steel-furnace",side*x-0.5,y-0.5)
        furnace.insert{name="coal",count=40}
        furnace.insert{name=y<0 and "iron-ore" or "copper-ore",count=80}
        local arm=place("burner-inserter",side*x,y+1,defines.direction.north)
        arm.insert{name="coal",count=20}
      end
    end
  end
  local e=place("gx-trading-terminal",0,0)
  e.insert{name="steel-plate",count=1200}
  e.insert{name="iron-plate",count=1500}
  return e
end

script.on_event(defines.events.on_player_created,function(event)
  local p=game.get_player(event.player_index)
  if not storage.terminal then
    p.surface.always_day=true
    p.surface.daytime=0
    p.teleport({0.5,5.5})
    storage.terminal=yard(p.surface,p.force)
    p.force.technologies["gx-orbital-trade"].researched=true
  end
  p.teleport({0.5,4.5})
  p.insert{name="gx-trading-terminal",count=1}
  p.opened=storage.terminal
  p.print({"gx.welcome"})
end)
