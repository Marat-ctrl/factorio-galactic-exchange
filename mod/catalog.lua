-- Derived data only. Rebuilt on load, mod changes, research and setting changes.
local C = {}
local goods, groups, permissions
local excluded = {blueprint=true, ["blueprint-book"]=true, ["deconstruction-item"]=true,
  ["upgrade-item"]=true, ["selection-tool"]=true, ["copy-paste-tool"]=true,
  ["spidertron-remote"]=true, ["item-with-inventory"]=true, ["item-with-tags"]=true}
local anchor = {
  ["iron-plate"]=100, ["copper-plate"]=180, ["steel-plate"]=650, ["iron-ore"]=70,
  ["copper-ore"]=120, stone=60, coal=90, wood=60, ["raw-fish"]=200, ice=80,
  ["uranium-ore"]=650, ["uranium-235"]=90000, ["uranium-238"]=650,
  ["depleted-uranium-fuel-cell"]=500, scrap=480, calcite=250, ["tungsten-ore"]=500,
  ["holmium-ore"]=800, ["lithium"]=800, ["yumako"]=150, jellynut=150, spoilage=30,
  ["biter-egg"]=5000, ["pentapod-egg"]=3500, ["promethium-asteroid-chunk"]=45000,
  ["metallic-asteroid-chunk"]=2000, ["oxide-asteroid-chunk"]=2000, ["carbonic-asteroid-chunk"]=2000,
  ["plastic-bar"]=300, ["solid-fuel"]=220, sulfur=160, carbon=200
}
local aliases = {["electronic-circuit"]="green circuit",["advanced-circuit"]="red circuit",
  ["processing-unit"]="blue circuit",["transport-belt"]="yellow belt",
  ["fast-transport-belt"]="red belt",["express-transport-belt"]="blue belt"}
local function display(name)
  return (name:gsub("%-"," "):gsub("^%l",string.upper))
end

local function build()
  goods,groups,permissions={},{},{}
  for name,p in pairs(prototypes.item) do
    if not p.hidden and not p.parameter and not excluded[p.type] and p.subgroup.name~="spawnables"
      and not p.flags["only-in-cursor"] then
      local group=p.group.name
      local g={name=name,label=display(name),group=group,stack=p.stack_size,
        limit=math.min(10000,10*p.stack_size),base=anchor[name],
        search=(display(name).." "..(aliases[name] or "")):lower()}
      goods[name]=g
      groups[group]=display(group)
    end
  end
  -- Use ordinary production recipes only. Recycling and reverse recipes never
  -- contribute to the price. Unresolved inputs use a provisional material cost.
  local function value(name,depth)
    local g=goods[name]
    if not g then return 200 end
    if g.base then return g.base end
    if depth>20 or g.visiting then return 200 end
    g.visiting=true
    local recipe=prototypes.recipe[name]
    local price
    if recipe then
      local output=0
      for _,product in pairs(recipe.products) do
        if product.name==name then output=product.amount or 1 end
      end
      if output>0 then
        local sum=0
        for _,input in pairs(recipe.ingredients) do
          sum=sum+input.amount*(input.type=="fluid" and 8 or value(input.name,depth+1))
        end
        price=(sum+recipe.energy*6)/output
      end
    end
    g.visiting=nil
    g.base=math.max(10,math.min(10000000,math.floor((price or 60000/g.stack)+0.5)))
    return g.base
  end
  for name in pairs(goods) do value(name,0) end
end
function C.reset() goods=nil end
function C.all() if not goods then build() end; return goods end
function C.get(k) return C.all()[k] end
function C.groups() C.all(); return groups end
function C.invalidate() permissions={} end
function C.mode()
  return script.level.level_name=="exchange-lab" and "all" or settings.global["gx-catalog"].value
end

local function unlocked(force)
  local list={}
  for _,r in pairs(force.recipes) do
    if r.enabled and not r.hidden and not r.name:find("recycling",1,true) then
      for _,out in pairs(r.products) do
        if out.type=="item" and goods[out.name] then list[out.name]=goods[out.name] end
      end
    end
  end
  for _,name in ipairs({"wood","stone","iron-ore","copper-ore","coal","raw-fish","pistol","spoilage"}) do
    list[name]=goods[name]
  end
  local function grant(technology,names)
    local tech=force.technologies[technology]
    if tech and tech.researched then for _,n in ipairs(names) do list[n]=goods[n] end end
  end
  grant("uranium-mining",{"uranium-ore"})
  grant("nuclear-power",{"depleted-uranium-fuel-cell"})
  grant("space-platform",{"ice","metallic-asteroid-chunk","carbonic-asteroid-chunk","oxide-asteroid-chunk"})
  grant("planet-discovery-vulcanus",{"calcite","tungsten-ore"})
  grant("planet-discovery-gleba",{"yumako","jellynut","pentapod-egg"})
  grant("planet-discovery-fulgora",{"scrap","holmium-ore"})
  grant("promethium-science-pack",{"promethium-asteroid-chunk"})
  -- Recipes without a technology (including byproducts and resources).
  if list["uranium-fuel-cell"] then list["depleted-uranium-fuel-cell"]=goods["depleted-uranium-fuel-cell"] end
  if list["promethium-science-pack"] then list["promethium-asteroid-chunk"]=goods["promethium-asteroid-chunk"] end
  return list
end
function C.for_force(force)
  C.all()
  if C.mode()=="all" then return goods end
  if not permissions[force.index] then permissions[force.index]=unlocked(force) end
  return permissions[force.index]
end
return C
