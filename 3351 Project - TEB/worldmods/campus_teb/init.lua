
local storage = core.get_mod_storage()
local busy = false
local function p(x,y,z) return {x=x,y=y,z=z} end
local function box(x1,y1,z1,x2,y2,z2,n)
 for z=z1,z2 do for y=y1,y2 do for x=x1,x2 do
  core.set_node(p(x,y,z),{name=n})
 end end end
end
local beige='default:silver_sandstone_block'
local trim='default:silver_sandstone_brick'
local glass='default:glass'
local roof='default:stone_block'
local steel='default:steelblock'

local function shell(x1,x2,h)
 box(x1,9,20,x2,9,43,beige)
 box(x1,10,20,x2,h,43,'air')
 box(x1,10,20,x2,h,20,beige)
 box(x1,10,43,x2,h,43,beige)
 box(x1,10,20,x1,h,43,beige)
 box(x2,10,20,x2,h,43,beige)
 for y=14,h-2,5 do
  box(x1+1,y,21,x2-1,y,42,'default:stonebrick')
  -- Continuous corridor beside courtyard windows; approximate offices behind it.
  box(x1+1,y-4,29,x2-1,y-1,29,beige)
  for x=x1+5,x2-3,10 do
   box(x,y-4,30,x,y-1,42,beige)
   box(x-2,y-4,29,x-1,y-2,29,'air')
  end
  for x=x1+4,x2-3,10 do box(x,y-1,25,x,y-1,25,'default:meselamp') end
 end
 box(x1,h,20,x2,h,43,roof)
 for _,z in ipairs({20,43}) do box(x1,h+1,z,x2,h+1,z,trim) end
 for _,x in ipairs({x1,x2}) do box(x,h+1,20,x,h+1,43,trim) end
end

local function build_teb()
 -- Four-storey teaching wing and taller laboratory/mechanical wing.
 shell(-99,-64,29); shell(-63,-10,30)
 for _,z in ipairs({20,43}) do
  for x=-96,-68,5 do
   for y=11,21,5 do box(x,y,z,x+1,y+2,z,glass) end
   box(x,26,z,x+1,27,z,glass)
   box(x-1,10,z-1,x-1,24,z+1,trim)
  end
  for x=-57,-14,5 do
   box(x,11,z,x+1,28,z,glass)
   for y=14,24,5 do box(x,y,z,x+1,y,z,steel) end
   box(x-1,10,z-1,x-1,29,z+1,trim)
  end
  -- Glazed connector and solid service tower at the junction.
  box(-65,10,z,-62,29,z,glass)
  box(-61,10,z-1,-58,31,z+1,beige)
 end
 for _,x in ipairs({-99,-10}) do
  for _,z in ipairs({25,37}) do box(x,11,z,x,28,z+1,glass) end
 end
 -- Accessible entrance from the courtyard, and a second street entrance.
 box(-66,10,20,-63,12,20,'air')
 box(-68,13,17,-61,13,21,steel)
 box(-68,10,17,-68,12,17,steel)
 box(-61,10,17,-61,12,17,steel)
 box(-66,10,43,-63,12,43,'air')
 -- Stair at each end: each flight climbs five nodes, with landings.
 for _,sx in ipairs({-98,-16}) do
  for base=9,24,5 do
   for i=1,5 do
    box(sx,base+i,31+i,sx+3,base+i,31+i,beige)
    box(sx,base+i+1,31+i,sx+3,base+i+3,31+i,'air')
   end
   box(sx,base+5,37,sx+3,base+5,41,beige)
  end
 end
 -- Raised mechanical enclosure, main duct, extraction stack and rooftop fans.
 box(-56,31,24,-14,34,39,steel)
 box(-55,35,24,-15,35,39,roof)
 box(-52,36,29,-19,36,30,steel)
 for x=-49,-21,7 do
  box(x,36,27,x+2,37,29,steel)
  box(x+1,38,28,x+1,38,28,'default:obsidian')
 end
 box(-50,36,32,-48,43,34,steel)
 box(-51,44,31,-47,44,35,roof)
 for _,x in ipairs({-91,-81,-72}) do
  box(x,30,33,x+2,31,35,steel)
  box(x+1,32,34,x+1,32,34,'default:obsidian')
 end
 local sign=p(-67,11,18)
 core.set_node(sign,{name='default:sign_wall_steel',param2=4})
 core.get_meta(sign):set_string('text','TEB - Thompson Engineering Building\nCourtyard entrance')
 core.get_meta(sign):set_string('infotext','TEB - Thompson Engineering Building')
end

local function move_seb()
 local snapshot={}
 for z=10,35 do for y=10,16 do for x=-5,25 do
  local pos=p(x,y,z)
  snapshot[#snapshot+1]={pos=pos,node=core.get_node(pos),meta=core.get_meta(pos):to_table()}
 end end end
 for _,v in ipairs(snapshot) do
  local dest=p(v.pos.x-127,v.pos.y-1,v.pos.z-25)
  core.set_node(dest,v.node); core.get_meta(dest):from_table(v.meta)
 end
 box(-5,10,10,25,16,35,'air')
 weve_seb_relocate_origin(p(-117,9,-15))
end

local function landscape()
 -- Only landscape the space between the existing ACEB and new TEB.
 box(-134,7,-13,-102,8,12,'default:dirt')
 box(-134,9,-13,-102,9,12,'default:stonebrick')
 box(-100,8,-13,-8,8,18,'default:dirt_with_grass')
 box(-100,9,3,-8,9,6,'default:stonebrick')
 box(-119,9,0,-114,9,20,'default:stonebrick')
 box(-68,9,-13,-61,9,20,'default:stonebrick')
 box(-101,9,17,-8,9,19,'default:stonebrick')
 box(-101,9,44,-8,9,46,'default:stonebrick')
 -- Street on the far side of TEB, with parking bays.
 box(-103,8,47,-6,8,58,'default:stone')
 for x=-99,-9,9 do box(x,9,48,x,9,52,'default:silver_sandstone') end
 for x=-98,-11,8 do box(x,9,57,x+3,9,57,'default:silver_sandstone') end
 -- Small planted beds and benches leave the main paths unobstructed.
 for _,x in ipairs({-91,-76,-48,-31,-15}) do
  box(x,9,10,x+3,9,12,'default:dirt_with_grass')
  box(x,10,10,x+3,10,12,'default:leaves')
  box(x,10,0,x+3,10,0,'default:wood')
 end
end

local function execute(done)
 if busy or storage:get_int('built')==1 then return false,'Campus layout already built or in progress.' end
 busy=true
 core.emerge_area(p(-135,7,-15),p(27,45,60),function(_,action,remaining)
  if action==core.EMERGE_CANCELLED or action==core.EMERGE_ERRORED then busy='failed' end
  if remaining~=0 then return end
  if busy=='failed' then busy=false; if done then done(false,'Map loading failed.') end; return end
  move_seb(); landscape(); build_teb()
  storage:set_int('built',1); busy=false
  core.fix_light(p(-135,7,-15),p(27,45,60))
  core.log('action','CAMPUS_BUILD_OK: TEB added; SEB moved; ACEB retained.')
  if done then done(true,'TEB added. Visit with /campus_teb_visit') end
 end)
 return true,'Building campus layout...'
end
core.register_chatcommand('campus_teb_build',{
 description='Apply this world-specific layout once; use only in a backup of 3351 Project',
 privs={server=true},
 func=function(name)
  return execute(function(_,msg) core.chat_send_player(name,msg) end)
 end,
})
core.register_chatcommand('campus_teb_visit',{
 description='Visit the TEB courtyard entrance',
 func=function(name)
  if storage:get_int('built')~=1 then return false,'TEB has not been built yet.' end
  local player=core.get_player_by_name(name)
  if player then player:set_pos(p(-65,10,15)); player:set_look_horizontal(math.pi) end
  return true,'TEB courtyard entrance'
 end,
})
-- Used only for the offline build of the supplied world copy.
if core.settings:get_bool('campus_teb_offline_build',false) then
 core.register_on_mods_loaded(function() core.after(0,function()
  local ok,msg=execute(function(success,result)
   core.log(success and 'action' or 'error',result)
   core.after(1,function() core.request_shutdown('Campus build complete',false,0) end)
  end)
  if not ok then core.log('error',msg); core.request_shutdown(msg,false,0) end
 end) end)
end
