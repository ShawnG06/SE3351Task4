-- Only place into air or replace these explicitly selected courtyard floor nodes.
-- Original SEB nodes and ACEB signs remain in place.
local storage=core.get_mod_storage()
local function place(pos,node,owner,is_pad)
 if core.is_protected(pos,owner) then return false end
 local old=core.get_node(pos).name
 if old == node then return true end
 if old ~= "air" and not (is_pad and (old == "default:stonebrick" or old == "default:dirt_with_grass")) then return false end
 core.set_node(pos,{name=node})
 core.get_meta(pos):set_string("infotext",core.registered_nodes[node].description.." (right-click)")
 return true
end
core.register_chatcommand("weve_install",{
 description="Install WEVE board, return pads and information nodes in this campus",privs={server=true},
 func=function(name)
  local failed=false
  core.emerge_area({x=-135,y=7,z=-35},{x=0,y=20,z=47},function(_,action,left)
   failed=failed or action==core.EMERGE_CANCELLED or action==core.EMERGE_ERRORED
   if left~=0 then return end
   if failed then core.chat_send_player(name,"Map loading failed; installation cancelled."); return end
   local count,total=0,0
   local function add(pos,node,pad) total=total+1;if place(pos,node,name,pad) then count=count+1 end end
   add(weve.config.board,"weve_tour:board")
   add(vector.add(weve.config.board,{x=0,y=0,z=2}),"weve_tour:wall_map")
   for _,pos in ipairs(weve.config.returns) do add(pos,"weve_tour:return_pad",true) end
   for _,p in ipairs(weve.config.pois) do
    -- Add an information panel beside each original sign, without replacing it.
    local node="weve_tour:info_"..p.id:lower()
    local installed=false
    for _,offset in ipairs({{x=0,y=0,z=1},{x=1,y=0,z=0},{x=-1,y=0,z=0},{x=0,y=0,z=-1},{x=0,y=1,z=0},{x=2,y=0,z=0},{x=-2,y=0,z=0}}) do
     local pos=vector.add(p.sign_position,offset)
     if place(pos,node,name,false) then
      installed=true
      core.log("action","WEVE_PANEL "..p.id.." "..core.pos_to_string(pos))
      break
     end
    end
    total=total+1
    if installed then count=count+1 end
   end
   storage:set_int("installed",count)
   core.log("action","WEVE_INSTALL "..count.."/"..total)
   core.chat_send_player(name,"WEVE installation: "..count.."/"..total.." nodes installed; occupied or protected locations were skipped. /weve_tour opens travel.")
  end)
  return true,"Loading campus for installation..."
 end,
})
