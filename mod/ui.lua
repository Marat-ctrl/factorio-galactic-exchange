local C=require("catalog")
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
local function titleOf(key)
  local g=C.get(key)
  return g and ("[item="..key.."]  "..g.label) or "Removed item"
end
local function cargo(key,n)
  if not key or n==0 then return "—" end
  return (C.get(key) and "[item="..key.."]" or "?").." × "..n
end
local function dropdown(f,id,items,index,w)
  local d=f.add{type="drop-down",items=items,selected_index=index,tags={gx=id}}
  d.style.width=w
  return d
end

local function chart(f,b,s)
  local key=s.key
  local g=C.get(key)
  local values={}
  local lo,hi=math.huge,0
  for i,q in ipairs(b.series) do
    local v=q[key] or g.base
    values[i]=s.buy and math.max(v,g.base) or math.min(v,g.base)
    lo=math.min(lo,values[i]);hi=math.max(hi,values[i])
  end
  local box=f.add{type="frame",style="deep_frame_in_shallow_frame",direction="vertical"}
  box.style.width=320
  box.style.padding=7
  local bars=row(box)
  bars.style.vertical_align="bottom"
  bars.style.horizontal_spacing=4
  bars.style.height=48
  local floor=math.max(0,lo-math.max(5,math.floor((hi-lo)/5)))
  for i,v in ipairs(values) do
    local bar=bars.add{type="progressbar",value=1,tooltip="Cycle "..(b.cycle-#values+i).."   /   "..M.money(v)}
    bar.style.width=21
    bar.style.height=math.max(8,math.floor(44*(v-floor)/(hi-floor)))
    bar.style.color=i==#values and amber or mint
  end
  local r=row(box)
  r.style.horizontally_stretchable=true
  label(r,"Low  "..M.money(lo),nil,muted)
  fill(r)
  label(r,"High  "..M.money(hi),nil,muted)
end

local PAGE=9
function UI.list(s,b)
  local f=s.items
  f.clear()
  local inv=s.entity.get_inventory(defines.inventory.chest)
  local list={}
  local stock={}
  for _,stack in pairs(inv.get_contents()) do
    if stack.quality=="normal" then stock[stack.name]=M.stock(inv,stack.name) end
  end
  local query=s.query:lower():gsub("%-"," ")
  local available=C.for_force(s.entity.force)
  for key,g in pairs(available) do
    if (s.group==1 or s.groups[s.group]==g.group)
      and (not s.only or (stock[key] or 0)>0) and g.search:find(query,1,true) then
      list[#list+1]=key
    end
  end
  table.sort(list,function(a,z)
    if s.sort==1 and (stock[a] or 0)~=(stock[z] or 0) then return (stock[a] or 0)>(stock[z] or 0) end
    if s.sort>=3 then
      local x,y=M.price(b,a,s.buy),M.price(b,z,s.buy)
      if x~=y then
        if s.sort==3 then return x>y end
        return x<y
      end
    end
    return a<z
  end)
  local pages=math.max(1,math.ceil(#list/PAGE))
  s.page=math.min(pages,math.max(1,s.page))
  local start=(s.page-1)*PAGE+1
  for i=start,math.min(#list,start+PAGE-1) do
    local k=list[i]
    local r=row(f)
    local pick=button(r,"pick:"..k,titleOf(k),254)
    pick.style.horizontal_align="left"
    pick.style.height=32
    pick.toggled=k==s.key
    pick.tooltip={"",prototypes.item[k].localised_name,"\n",k}
    label(r,tostring(stock[k] or 0),68,stock[k] and mint or muted)
    label(r,M.money(M.price(b,k,s.buy)),90,nil,"bold_label")
  end
  if #list==0 then label(f,"No matches. Change the search or filters.",nil,muted) end
  s.pageText.caption=#list.." results   /   Page "..s.page.." of "..pages
  s.back.enabled=s.page>1
  s.forward.enabled=s.page<pages
end

local function market(f,s,b)
  local left=card(f,462)
  local filters=row(left)
  label(filters,"Search",48,muted)
  s.search=filters.add{type="textfield",text=s.query,tags={gx="search"},tooltip="Search English item names or prototype IDs"}
  s.search.style.width=136
  button(filters,"clear","×",32)
  local groupNames={"All categories"}
  s.groups={""}
  for k,v in pairs(C.groups()) do
    s.groups[#s.groups+1]=k
    groupNames[#groupNames+1]=v
  end
  dropdown(filters,"group",groupNames,s.group,188)
  local opts=row(left)
  dropdown(opts,"sort",{"Stock first","Name A–Z","Price high first","Price low first"},s.sort,164)
  opts.add{type="checkbox",caption="In stock",state=s.only,tags={gx="only"}}
  fill(opts)
  label(opts,C.mode()=="all" and "All items" or "Researched",nil,amber)
  local header=row(left)
  label(header,"Commodity",254,muted)
  label(header,"Stock",68,muted)
  label(header,s.buy and "Buy price" or "Sell price",95,muted)
  s.items=left.add{type="flow",direction="vertical"}
  s.items.style.height=320
  s.items.style.vertical_spacing=3
  local nav=row(left)
  nav.style.horizontally_stretchable=true
  s.back=button(nav,"prev","‹",44)
  fill(nav)
  s.pageText=label(nav,"")
  fill(nav)
  s.forward=button(nav,"next","›",44)
  UI.list(s,b)

  local right=card(f,350)
  local g=C.get(s.key)
  local head=title(right,titleOf(s.key))
  head.style.maximal_width=316
  head.tooltip=prototypes.item[s.key].localised_name
  local mode=row(right)
  button(mode,"sell","Sell",155).toggled=not s.buy
  button(mode,"buy","Buy",155).toggled=s.buy
  chart(right,b,s)
  s.unit_price=pair(right,"Unit price")
  s.stock=pair(right,s.buy and "Free capacity" or "Eligible stock")
  local adjust=row(right)
  button(adjust,"minus","−",38)
  s.quantity=adjust.add{type="textfield",text=tostring(s.amount),numeric=true,allow_decimal=false,
    allow_negative=false,tags={gx="amount"},tooltip="Units per shipment, 1–"..g.limit}
  s.quantity.style.width=108
  button(adjust,"plus","+",38)
  button(adjust,"max","Max",100)
  s.slider=right.add{type="slider",minimum_value=1,maximum_value=g.limit,
    value=s.amount,value_step=1,discrete_slider=true,discrete_values=true,tags={gx="lots"}}
  s.slider.style.width=309
  line(right)
  s.gross=pair(right,s.buy and "Cost" or "Gross")
  if not s.buy then
    s.fee=pair(right,"Freight  (10%)")
    s.net=pair(right,"Net proceeds",amber)
    local cb=right.add{type="checkbox",caption="Buy with proceeds   [item="..s.target.."]",state=s.swap and s.key~=s.target,tags={gx="swap"}}
    cb.enabled=s.target~=s.key
    cb.tooltip="Select another item and use Buy → Set as import to change the target."
  else
    button(right,"pin",s.target==s.key and "Selected as import" or "Set as import",310).tooltip="Use sale proceeds to buy this item. Select the export item next."
  end
  s.after=pair(right,"Projected balance")
  s.receive=pair(right,"Estimated delivery",mint)
  s.submit=button(right,"queue","Queue shipment",nil,"green_button")
  s.submit.style.height=36
  s.submit.tooltip="One shipment per force. Normal quality only. Cargo is checked at departure."
  s.message=label(right,"",nil,muted)
  s.message.style.single_line=false
  s.message.style.maximal_width=312
end

local function orders(f,s,b)
  local c=card(f,818)
  title(c,"Next departure   /   One shared shipment")
  line(c)
  local o=b.order
  if not o then
    label(c,"No shipment queued. Select a commodity on the Market tab.")
    button(c,"Market","Choose cargo",190)
    return
  end
  local q=M.quote(b,o.key,o.amount,o.buy,o.target)
  label(c,titleOf(o.key).."   × "..o.amount.."    /    "..(o.buy and "Import" or "Export"),nil,nil,"heading_2_label")
  if o.entity.valid then
    local pos=o.entity.position
    label(c,"Terminal #"..o.entity.unit_number.."    ("..math.floor(pos.x)..", "..math.floor(pos.y)..")    "..(o.entity.surface.name=="nauvis" and "Nauvis" or o.entity.surface.name),nil,muted)
  end
  pair(c,"Unit price").caption=M.money(M.price(b,o.key,o.buy))
  if not o.buy then
    pair(c,"Freight").caption=M.money(q.fee)
  end
  pair(c,"Estimated credit change",amber).caption=M.money(q.net)
  pair(c,"Estimated delivery",mint).caption=cargo(o.buy and o.key or o.target,q.received)
  line(c)
  label(c,o.paused and "Paused. Quotes may change." or o.reason or "Queued. Cargo and free space are checked at departure.",nil,amber)
  local actions=row(c)
  button(actions,"pause",o.paused and "Resume" or "Pause",150)
  button(actions,"cancel","Cancel order",160,"red_button")
end

local function history(f,s,b)
  local area=card(f,818)
  title(area,"Settlement history   /   Last 50 shipments")
  local function cells(parent,values,color)
    local r=row(parent)
    for i,w in ipairs({60,115,98,94,110,106,108}) do label(r,values[i],w,color) end
    return r
  end
  cells(area,{"Cycle","Export","Quote","Freight","Import","Change","Balance"},muted)
  line(area)
  local list=area.add{type="scroll-pane",direction="vertical",horizontal_scroll_policy="never"}
  list.style.height=240
  list.style.width=742
  if #b.history==0 then label(list,"Completed shipments will appear here.") end
  for _,entry in ipairs(b.history) do
    local item=cargo(entry.key,entry.amount)
    local r=cells(list,{tostring(entry.cycle),item,M.money(entry.price),M.money(entry.fee),
      cargo(entry.target,entry.received)..(entry.partial and "*" or ""), (entry.delta>0 and "+" or "")..M.money(entry.delta),
      M.money(entry.balance)})
    r.children[6].style.font_color=entry.delta>=0 and mint or amber
    r.tooltip="Terminal #"..entry.unit.."   /   Import price "..M.money(entry.cost)
  end
  label(area,"* Partial delivery. Remaining credits are kept.",nil,muted)
end

function UI.refresh(s,b,remaining)
  if not s.frame.valid then return end
  s.cash.caption="Credits   "..M.money(b.balance)
  s.clock.caption=string.format("Next shipment   %02d:%02d",math.floor(remaining/60),remaining%60)
  if s.tab~="Market" then return end
  local g=C.get(s.key)
  local inv=s.entity.get_inventory(defines.inventory.chest)
  local stock=s.buy and inv.get_insertable_count(s.key) or M.stock(inv,s.key)
  local target=not s.buy and s.swap and s.target~=s.key and s.target or nil
  local q=M.quote(b,s.key,s.amount,s.buy,target)
  s.unit_price.caption=M.money(M.price(b,s.key,s.buy))
  s.after.caption=q.net+b.balance>=0 and M.money(b.balance+q.net) or "Insufficient credits"
  s.stock.caption=tostring(stock)
  s.slider.slider_value=s.amount
  s.gross.caption=M.money(q.gross)
  if not s.buy then
    s.fee.caption="−"..M.money(q.fee)
    s.net.caption=M.money(q.gross-q.fee)
  end
  s.receive.caption=cargo(s.buy and s.key or target,q.received)
  local blocked=s.buy and b.balance<q.gross
  s.submit.enabled=not b.order and not blocked and not s.invalid
  s.message.caption=b.order and "Shipment queued. Manage it in Orders." or s.invalid and ("Enter 1 to "..g.limit.." units.")
    or blocked and "Reduce quantity or sell cargo first."
    or stock<s.amount and (s.buy and "Limited space. Partial delivery possible." or "Load cargo before departure.")
    or b.notice or "Normal quality only."
end

function UI.draw(s,b,remaining)
  local f=s.frame
  s.invalid=false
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
  body.style.height=s.tab=="Orders" and 310 or s.tab=="Market" and 482 or 360
  body.style.horizontal_spacing=6
  if s.tab=="Market" then market(body,s,b)
  elseif s.tab=="Orders" then orders(body,s,b)
  else history(body,s,b) end
  UI.refresh(s,b,remaining)
end
return UI
