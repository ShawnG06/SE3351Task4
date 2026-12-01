-- Conservative full-node landings: solid full floor, two air nodes, no hazards.
function weve.safe_landing(pos)
 for dy = 0, 2 do
  for radius = 0, 3 do
   for dx = -radius, radius do for dz = -radius, radius do
    if math.max(math.abs(dx), math.abs(dz)) == radius then
     local p = vector.round(vector.add(pos, {x=dx,y=dy,z=dz}))
     local floor = core.get_node_or_nil(vector.add(p,{x=0,y=-1,z=0}))
     local feet = core.get_node_or_nil(p)
     local head = core.get_node_or_nil(vector.add(p,{x=0,y=1,z=0}))
     local def = floor and core.registered_nodes[floor.name]
     if def and def.walkable and (def.drawtype == nil or def.drawtype == "normal")
      and (def.damage_per_second or 0) == 0 and (def.liquidtype or "none") == "none"
      and (not def.groups or (def.groups.falling_node or 0) == 0)
      and feet and feet.name == "air" and head and head.name == "air" then
       return {x=p.x,y=p.y-0.49,z=p.z}
     end
    end
   end end
  end
 end
end
core.register_chatcommand("weve_verify", {
 description="List configured WEVE stops; travel checks each landing after map loading",
 func=function()
  local lines={}
  for _,p in ipairs(weve.config.pois) do lines[#lines+1]=p.id.." "..p.name.." "..core.pos_to_string(p.position) end
  return true,table.concat(lines,"\n")
 end,
})
