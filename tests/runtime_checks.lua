local function run()
 core.emerge_area({x=-135,y=7,z=-35},{x=0,y=20,z=47},function(_,action,left)
  if left ~= 0 then return end
  local failures=0
  for _,p in ipairs(weve.config.pois) do
   local landing=weve.safe_landing(p.position)
   core.log(landing and "action" or "error","WEVE_LANDING "..p.id.." "..(landing and core.pos_to_string(landing) or "FAIL"))
   if not landing then failures=failures+1 end
  end
  assert(weve.safe_landing(weve.config.hub),"Hub unsafe")
  -- Test occupied and hazardous landing rejection in isolated loaded space.
  local target={x=-5,y=17,z=45}
  for x=-4,4 do for y=-2,5 do for z=-4,4 do core.set_node(vector.add(target,{x=x,y=y,z=z}),{name="default:stone"}) end end end
  assert(not weve.safe_landing(target),"Solid wall accepted")
  core.registered_chatcommands.weve_install.func("SE3351")
  core.after(3,function()
   local count=0
   for _,p in ipairs(weve.config.pois) do if weve.safe_landing(p.position) then count=count+1 end end
   core.log("action","WEVE_TEST_RESULT safe="..count.."/12")
   core.log("action","WEVE_BOARD "..core.get_node(weve.config.board).name)
   for _,pos in ipairs(weve.config.returns) do core.log("action","WEVE_PAD "..core.pos_to_string(pos).." "..core.get_node(pos).name) end
   core.request_shutdown("WEVE test complete",false,0)
  end)
 end)
end
core.register_on_mods_loaded(function() core.after(0,run) end)
