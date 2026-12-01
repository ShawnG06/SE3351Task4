function weve.show_information(player,poi)
 local e=core.formspec_escape
 local form="formspec_version[4]size[12,8]label[0.5,0.5;"..e(poi.id.."  "..poi.name).."]"..
 "textarea[0.5,1;11,2.3;;;"..e(poi.building.." · Floor "..tostring(poi.floor).."\n"..poi.description).."]"
 if poi.photo ~= "" then form=form.."image[0.5,3.5;5,3;"..e(poi.photo).."]"
 else form=form.."label[0.5,3.8;Laboratory photograph not supplied.]" end
 form=form.."field[0.5,6;11,0.8;reference;Program reference (copy URL);"..e(poi.program_url ~= "" and poi.program_url or "Reference not supplied").."]"
 core.show_formspec(player:get_player_name(),"weve_tour:info",form.."button_exit[8.5,7;3,0.7;close;Close]")
end
for _,poi in ipairs(weve.config.pois) do
 core.register_node("weve_tour:info_"..poi.id:lower(),{
  description=poi.id.." "..poi.name,tiles={poi.photo ~= "" and poi.photo or "weve_information.png"},groups={cracky=2},
  on_rightclick=function(_,_,player) weve.show_information(player,poi) end,
 })
end
core.register_node("weve_tour:wall_map",{description="WEVE Campus Directory",tiles={"weve_aceb_map.png"},groups={cracky=2},
 on_rightclick=function(_,_,player) weve.show_board(player) end})
