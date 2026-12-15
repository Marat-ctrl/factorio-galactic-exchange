local M = require("market")
local UI = {}
local amber, mint, muted = {1,0.75,0.32}, {0.51,0.92,0.76}, {0.78,0.8,0.82}
local function row(parent)
  local f = parent.add{type="flow", direction="horizontal"}
  f.style.vertical_align="center"
  return f
end
local function label(parent,text,width,color,style)
  local l = parent.add{type="label",caption=text,style=style or "label"}
  if width then l.style.width=width end
  if color then l.style.font_color=color end
  return l
end
local function fill(f)
  local spacer=f.add{type="empty-widget"}
  spacer.style.horizontally_stretchable=true
  return spacer
end
local function button(f,id,text,width,style)
  local b=f.add{type="button",name="gx_"..id,caption=text,style=style or "button",tags={gx=id}}
  if width then b.style.width=width else b.style.horizontally_stretchable=true end
  return b
end
local function card(f,width)
  local c=f.add{type="frame",direction="vertical",style="inside_shallow_frame"}
  c.style.width=width
  c.style.padding=12
  c.style.vertically_stretchable=true
  return c
end
local function pair(f,text,color)
  local r=row(f)
  r.style.horizontally_stretchable=true
  label(r,text,nil,muted)
  fill(r)
  return label(r,"",nil,color,"bold_label")
end
local function title(f,text)
  return label(f,text,nil,amber,"heading_2_label")
end
local function line(f) f.add{type="line"} end
local function plate(k) return "[item="..M.goods[k].name.."]  "..M.goods[k].label end

local function chart(f,b,key)
  local prices=b.series
  local lo,hi=math.huge,0
  for _,q in ipairs(prices) do lo=math.min(lo,q[key]); hi=math.max(hi,q[key]) end
  title(f,"Price history   /   "..M.goods[key].label)
  local chartbox=f.add{type="frame",style="deep_frame_in_shallow_frame",direction="vertical"}
  chartbox.style.width=396
  chartbox.style.padding=8
  local bars=row(chartbox)
  bars.style.vertical_align="bottom"
  bars.style.horizontal_spacing=5
  bars.style.height=104
  local floor=math.max(0,lo-math.max(5,math.floor((hi-lo)/5)))
  for i,q in ipairs(prices) do
    local h=math.floor(98*(q[key]-floor)/(hi-floor))
    local bar=bars.add{type="progressbar",value=1,tooltip="Cycle "..(b.cycle-#prices+i).."   /   "..M.money(q[key])}
    bar.style.width=26
    bar.style.height=math.max(8,h)
    bar.style.color=i==#prices and amber or mint
  end
  local range=row(chartbox)
  range.style.horizontally_stretchable=true
  label(range,"Low  "..M.money(lo),nil,muted)
  fill(range)
  label(range,#prices==1 and "Opening quote" or #prices.." quotes",nil,amber)
  fill(range)
  label(range,"High  "..M.money(hi),nil,muted)
end

local function market(f,s,b)
  local left=card(f,428)
  local header=row(left)
  label(header,"Commodity",197,muted)
  label(header,"Action",75,muted)
  label(header,"Price",66,muted)
  label(header,"Trend",nil,muted)
  for _,k in ipairs({"iron","steel","copper"}) do
    local r=row(left)
    local pick=button(r,k,plate(k),196)
    pick.toggled=k==s.key
    pick.style.horizontal_align="left"
    pick.style.height=40
    label(r,k=="copper" and "Buy" or "Sell",76,muted)
    label(r,M.money(b.prices[k]),64,nil,"bold_label")
    local change=b.prices[k]-(b.series[#b.series-1] or b.prices)[k]
    label(r,change==0 and "—" or (change>0 and "+" or "")..M.money(change),nil,change<0 and amber or mint)
  end
  line(left)
  chart(left,b,s.key)

  local right=card(f,346)
  local g=M.goods[s.key]
  local buy=s.key=="copper"
  title(right,(buy and "Buy   " or "Sell   ")..plate(s.key))
  s.unit_price=pair(right,"Unit price")
  s.stock=pair(right,buy and "Free capacity" or "In terminal")
  local adjust=row(right)
  button(adjust,"minus","−",42)
  s.quantity=label(adjust,"",207,nil,"bold_label")
  s.quantity.style.horizontal_align="center"
  button(adjust,"plus","+",42)
  s.slider=right.add{type="slider",minimum_value=1,maximum_value=g.limit,
    value=s.lots,value_step=1,discrete_slider=true,discrete_values=true,tags={gx="lots"}}
  s.slider.style.width=302
  line(right)
  s.gross=pair(right,buy and "Cost" or "Gross")
  if not buy then
    s.fee=pair(right,"Freight  (10%)")
    s.net=pair(right,"Net proceeds",amber)
    right.add{type="checkbox",caption="Buy copper with proceeds",state=s.swap,tags={gx="swap"}}
  else
    s.budget=pair(right,"Available credits",amber)
  end
  s.after=pair(right,"Projected balance")
  s.receive=pair(right,"Estimated delivery",mint)
  s.submit=button(right,"queue","Queue shipment",nil,"green_button")
  s.submit.style.height=40
  s.submit.tooltip="One shipment per force. Only normal quality. Orders settle at departure."
  s.message=label(right,"",nil,muted)
  s.message.style.single_line=false
  s.message.style.maximal_width=310
end

local function orders(f,s,b)
  local c=card(f,780)
  title(c,"Next departure   /   One shared shipment")
  line(c)
  local o=b.order
  if not o then
    label(c,"No shipment queued. Select a commodity on the Market tab.")
    button(c,"Market","Choose cargo",190)
    return
  end
  local q=M.quote(b,o.key,o.lots,o.swap)
  label(c,plate(o.key).."   × "..q.amount.."    /    "..(o.key=="copper" and "Import" or "Export"),nil,nil,"heading_2_label")
  if o.entity.valid then
    local pos=o.entity.position
    label(c,"Terminal #"..o.entity.unit_number.."    ("..math.floor(pos.x)..", "..math.floor(pos.y)..")    "..(o.entity.surface.name=="nauvis" and "Nauvis" or o.entity.surface.name),nil,muted)
  end
  pair(c,"Unit price").caption=M.money(b.prices[o.key])
  if o.key~="copper" then
    pair(c,"Freight").caption=M.money(q.fee)
  end
  pair(c,"Estimated credit change",amber).caption=M.money(q.net)
  pair(c,"Estimated copper delivery",mint).caption=q.copper.." plates"
  line(c)
  label(c,o.paused and "Paused. Quotes may change." or o.reason or "Queued. Cargo and free space are checked at departure.",nil,amber)
  local actions=row(c)
  button(actions,"pause",o.paused and "Resume" or "Pause",150)
  button(actions,"cancel","Cancel order",160,"red_button")
end

local function history(f,s,b)
  local area=card(f,780)
  title(area,"Settlement history   /   Last 50 shipments")
  local function cells(parent,values,color)
    local r=row(parent)
    for i,w in ipairs({68,156,80,82,82,108,118}) do label(r,values[i],w,color) end
    return r
  end
  cells(area,{"Cycle","Export","Quote","Freight","Copper","Change","Balance"},muted)
  line(area)
  local list=area.add{type="scroll-pane",direction="vertical",horizontal_scroll_policy="never"}
  list.style.height=240
  list.style.width=742
  if #b.history==0 then label(list,"Completed shipments will appear here.") end
  for _,entry in ipairs(b.history) do
    local item=entry.amount>0 and "[item="..M.goods[entry.key].name.."]  × "..entry.amount or "Import only"
    local r=cells(list,{tostring(entry.cycle),item,M.money(entry.price),M.money(entry.fee),
      tostring(entry.copper)..(entry.partial and "*" or ""), (entry.delta>0 and "+" or "")..M.money(entry.delta),
      M.money(entry.balance)})
    r.children[6].style.font_color=entry.delta>=0 and mint or amber
    r.tooltip="Terminal #"..entry.unit.."   /   Copper price "..M.money(entry.cost)
  end
  label(area,"* Partial delivery. Remaining credits are kept.",nil,muted)
end

function UI.refresh(s,b,remaining)
  if not s.frame.valid then return end
  s.cash.caption="Credits   "..M.money(b.balance)
  s.clock.caption=string.format("Next shipment   %02d:%02d",math.floor(remaining/60),remaining%60)
  if s.tab~="Market" then return end
  local g=M.goods[s.key]
  local buy=s.key=="copper"
  local inv=s.entity.get_inventory(defines.inventory.chest)
  local stock=buy and inv.get_insertable_count("copper-plate") or inv.get_item_count{name=g.name,quality="normal"}
  local q=M.quote(b,s.key,s.lots,s.swap)
  s.unit_price.caption=M.money(b.prices[s.key])
  s.after.caption=q.net+b.balance>=0 and M.money(b.balance+q.net) or "Insufficient credits"
  s.stock.caption=stock.." plates"
  s.slider.slider_value=s.lots
  s.quantity.caption=q.amount.." plates"
  s.gross.caption=M.money(q.gross)
  if buy then s.budget.caption=M.money(b.balance)
  else
    s.fee.caption="−"..M.money(q.fee)
    s.net.caption=M.money(q.gross-q.fee)
  end
  s.receive.caption=q.copper.." copper"
  local blocked=buy and b.balance<q.gross
  s.submit.enabled=not b.order and not blocked
  s.message.caption=b.order and "Shipment queued. Manage it in Orders." or blocked and "Reduce quantity or sell cargo first."
    or stock<q.amount and (buy and "Limited space. Partial delivery possible." or "Load cargo before departure.")
    or b.notice or "Normal quality only."
end

function UI.draw(s,b,remaining)
  local f=s.frame
  f.clear()
  f.style.padding=12
  local top=row(f)
  top.style.horizontally_stretchable=true
  label(top,"Galactic Exchange",nil,nil,"frame_title")
  local drag=top.add{type="empty-widget",style="draggable_space"}
  drag.style.horizontally_stretchable=true
  drag.style.height=24
  drag.drag_target=f
  button(top,"inventory","Inventory",120)
  top.add{type="sprite-button",sprite="utility/close",style="frame_action_button",tags={gx="close"}}
  local tabs=row(f)
  for _,tab in ipairs({"Market","Orders","History"}) do
    local btn=button(tabs,tab,tab..(tab=="Orders" and b.order and "  (1)" or ""),145)
    btn.toggled=s.tab==tab
  end
  fill(tabs)
  label(tabs,"Terminal #"..s.entity.unit_number,nil,muted)
  local info=row(f)
  info.style.horizontally_stretchable=true
  label(info,s.entity.surface.name=="nauvis" and "[planet=nauvis]  Nauvis" or s.entity.surface.name,190,nil,"bold_label")
  local icon=info.add{type="sprite",sprite="gx-credit"}
  icon.style.size=26
  icon.style.stretch_image_to_widget_size=true
  s.cash=label(info,"",220,amber,"bold_label")
  fill(info)
  s.clock=label(info,"",nil,nil,"bold_label")
  local body=row(f)
  body.style.height=s.tab=="Orders" and 300 or 360
  body.style.horizontal_spacing=6
  if s.tab=="Market" then market(body,s,b)
  elseif s.tab=="Orders" then orders(body,s,b)
  else history(body,s,b) end
  UI.refresh(s,b,remaining)
end
return UI
