local pending, sessions = {}, {}
local esc = core.formspec_escape
function weve.travel(player, id)
 local name = player:get_player_name()
 if pending[name] then return end
 local target = id == "hub" and weve.config.hub or (weve.by_id[id] and weve.by_id[id].position)
 if not target then return end
 local request = {}
 pending[name] = request
 local failed = false
 core.emerge_area(vector.add(target,{x=-4,y=-2,z=-4}),vector.add(target,{x=4,y=5,z=4}),function(_,action,left)
  failed = failed or action == core.EMERGE_CANCELLED or action == core.EMERGE_ERRORED
  if left ~= 0 then return end
  if pending[name] ~= request then return end
  pending[name] = nil
  if core.get_player_by_name(name) ~= player then return end
  local landing = not failed and weve.safe_landing(target)
  if not landing then core.chat_send_player(name,"No safe landing found. You have stayed in place."); return end
  player:set_pos(landing)
  player:add_velocity(vector.multiply(player:get_velocity(), -1))
  core.chat_send_player(name,id == "hub" and "Returned to WEVE hub." or "Arrived: "..weve.by_id[id].name)
 end)
 core.after(15,function() if pending[name] == request then pending[name]=nil; core.chat_send_player(name,"Travel timed out; please try again.") end end)
end
function weve.show_board(player)
 local name=player:get_player_name()
 sessions[name]=core.get_us_time()
 local form="formspec_version[4]size[14,10]label[0.5,0.5;WEVE campus travel — select a destination]"
 for i,p in ipairs(weve.config.pois) do
  local col=math.floor((i-1)/4); local row=(i-1)%4
  form=form.."button["..(0.5+col*4.5)..","..(1.2+row*1.65)..";4.25,1.4;go_"..p.id..";"..esc(p.id.."  "..p.building.."\n"..p.name).."]"
 end
 core.show_formspec(name,"weve_tour:board",form.."button_exit[10,8.7;3.5,0.8;close;Close]")
end
core.register_on_player_receive_fields(function(player,form,fields)
 if form ~= "weve_tour:board" then return end
 local name=player:get_player_name(); local opened=sessions[name]
 if not opened or core.get_us_time()-opened > 120000000 then return true end
 if fields.quit then sessions[name]=nil; return true end
 for _,p in ipairs(weve.config.pois) do
  if fields["go_"..p.id] then sessions[name]=nil; core.close_formspec(name,form); weve.travel(player,p.id); return true end
 end
 return true
end)
core.register_on_leaveplayer(function(player) local n=player:get_player_name(); pending[n]=nil; sessions[n]=nil end)
core.register_chatcommand("weve_tour",{description="Open the twelve-stop campus travel board",func=function(name)
 local player=core.get_player_by_name(name); if not player then return false,"Player unavailable" end
 weve.show_board(player);return true
end})
core.register_chatcommand("weve_hub",{description="Return safely to the WEVE hub",func=function(name)
 local player=core.get_player_by_name(name);if not player then return false,"Player unavailable" end
 weve.travel(player,"hub");return true
end})
core.register_node("weve_tour:board",{description="WEVE Travel Board",tiles={"weve_pad.png"},groups={cracky=2},
 on_rightclick=function(_,_,player) weve.show_board(player) end})
core.register_node("weve_tour:return_pad",{description="Return to WEVE Hub (right-click)",tiles={"weve_return_pad.png"},groups={cracky=2},
 on_rightclick=function(_,_,player) weve.travel(player,"hub") end})

-- Preserve legacy entry points while applying the same safe travel checks.
core.register_on_mods_loaded(function()
 if core.registered_chatcommands.weve_seb_visit then
  core.override_chatcommand("weve_seb_visit",{func=function(name,param)
   local id=param:match("^%s*(.-)%s*$"):upper()
   if not weve.by_id[id] or weve.by_id[id].building ~= "SEB" then return false,"Choose P05, P06, P07 or P08." end
   local player=core.get_player_by_name(name)
   if not player then return false,"Player unavailable" end
   weve.travel(player,id); return true,"Checking safe arrival..."
  end})
 end
 if core.registered_chatcommands.campus_teb_visit then
  core.override_chatcommand("campus_teb_visit",{func=function(name)
   local player=core.get_player_by_name(name)
   if not player then return false,"Player unavailable" end
   weve.travel(player,"P01"); return true,"Checking safe arrival..."
  end})
 end
end)
