weve = weve or {}
local path = core.get_modpath("weve_tour")
for _, file in ipairs({"config", "verification", "teleport", "information", "signage"}) do dofile(path .. "/" .. file .. ".lua") end
