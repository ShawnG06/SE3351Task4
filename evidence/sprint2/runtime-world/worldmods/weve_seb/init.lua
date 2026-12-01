local pois = dofile(core.get_modpath("weve_seb") .. "/pois.lua")
local esc = core.formspec_escape
local storage = core.get_mod_storage()
local placing = false

local function at(origin, offset)
    return {x = origin.x + offset[1], y = origin.y + offset[2], z = origin.z + offset[3]}
end

local function show_stop(player, poi)
    core.show_formspec(player:get_player_name(), "weve_seb:" .. poi.id,
        "formspec_version[4]size[12,5.9]label[0.45,0.55;" ..
        esc(poi.id .. "  " .. poi.title) .. "]" ..
        "textarea[0.45,1.0;11.1,2.25;;;" .. esc(poi.description) .. "]" ..
        "field[0.45,3.55;11.1,0.8;;Western University reference;" .. esc(poi.link) .. "]" ..
        "button_exit[8.7,4.75;2.85,0.8;close;Close]")
end

for _, poi in ipairs(pois) do
    local face = "weve_seb_" .. poi.id:lower() .. ".png"
    core.register_node("weve_seb:" .. poi.id:lower(), {
        description = poi.id .. " " .. poi.title,
        tiles = {face},
        groups = {cracky = 2},
        light_source = 6,
        on_rightclick = function(_, _, player)
            show_stop(player, poi)
        end,
    })
end

local function build(origin)
    local function box(x1, y1, z1, x2, y2, z2, material)
        for x = x1, x2 do
            for y = y1, y2 do
                for z = z1, z2 do
                    core.set_node(at(origin, {x, y, z}), {name = material})
                end
            end
        end
    end

    local stone = "default:stonebrick"
    local brick = "default:brick"
    local glass = "default:glass"
    local wood = "default:wood"
    local light = "default:meselamp"

    -- Floor, approach, outside walls and roof.
    box(-15, 0, 3, 15, 0, 25, stone)
    box(-3, 0, 0, 3, 0, 2, stone)
    box(-15, 1, 3, -15, 5, 25, brick)
    box(15, 1, 3, 15, 5, 25, brick)
    box(-14, 1, 25, 14, 5, 25, brick)
    box(-14, 1, 3, -3, 5, 3, brick)
    box(3, 1, 3, 14, 5, 3, brick)
    box(-2, 4, 3, 2, 5, 3, stone)
    box(-15, 6, 3, 15, 6, 25, stone)
    box(-4, 4, 1, 4, 4, 3, stone)
    box(-4, 1, 1, -4, 3, 1, stone)
    box(4, 1, 1, 4, 3, 1, stone)

    -- Repeated glazed bays, with the entrance centered on the facade.
    for _, x in ipairs({-12, -7, 5, 10}) do
        box(x, 2, 3, x + 2, 3, 3, glass)
    end
    for _, z in ipairs({6, 11, 16, 21}) do
        box(-15, 2, z, -15, 3, z + 2, glass)
        box(15, 2, z, 15, 3, z + 2, glass)
    end
    box(-4, 2, 25, 4, 4, 25, glass)

    -- Office fronts leave three-node openings off the central hall.
    for _, x in ipairs({-5, 5}) do
        box(x, 1, 8, x, 5, 8, stone)
        box(x, 1, 12, x, 5, 15, stone)
        box(x, 4, 9, x, 5, 11, stone)
    end
    box(-14, 1, 8, -6, 4, 8, stone)
    box(6, 1, 8, 14, 4, 8, stone)
    box(-14, 1, 15, -6, 4, 15, stone)
    box(6, 1, 15, 14, 4, 15, stone)
    box(-13, 1, 12, -10, 1, 13, wood)
    box(10, 1, 12, 13, 1, 13, wood)
    box(-3, 1, 22, 3, 1, 23, wood)

    for _, z in ipairs({6, 10, 14, 18, 22}) do
        box(0, 5, z, 0, 5, z, light)
    end
    box(-10, 5, 11, -10, 5, 11, light)
    box(10, 5, 11, 10, 5, 11, light)

    for _, poi in ipairs(pois) do
        local x, y, z = poi.sign[1], poi.sign[2], poi.sign[3]
        box(x, y - 1, z, x, y - 1, z, stone)
        local pos = at(origin, poi.sign)
        core.set_node(pos, {name = "weve_seb:" .. poi.id:lower()})
        core.get_meta(pos):set_string("infotext", poi.id .. " " .. poi.title .. " (right-click)")
    end
end

local ground = {
    air = true,
    ["default:dirt"] = true,
    ["default:dirt_with_grass"] = true,
    ["default:dry_dirt_with_dry_grass"] = true,
    ["default:dry_dirt"] = true,
}

local function find_obstruction(origin, name)
    for x = -15, 15 do
        for y = 0, 6 do
            for z = 0, 25 do
                local pos = at(origin, {x, y, z})
                local node = core.get_node(pos).name
                if core.is_protected(pos, name) or (node ~= "air" and (y ~= 0 or not ground[node])) then
                    return pos
                end
            end
        end
    end
end

core.register_chatcommand("weve_seb_place", {
    params = "<x> <floor-y> <z>",
    description = "Place the SEB import with its approach centered at x,y,z, extending toward +Z",
    privs = {server = true},
    func = function(name, param)
        if placing or storage:get_string("origin") ~= "" then
            return false, "SEB is already placed or placement is in progress in this world."
        end
        local x, y, z = param:match("^%s*(%-?%d+)%s+(%-?%d+)%s+(%-?%d+)%s*$")
        if not x then return false, "Usage: /weve_seb_place <x> <floor-y> <z>" end
        local origin = {x = tonumber(x), y = tonumber(y), z = tonumber(z)}
        if math.abs(origin.x) > 30000 or math.abs(origin.y) > 30000 or math.abs(origin.z) > 30000 then
            return false, "Keep each coordinate between -30000 and 30000."
        end
        placing = true
        local failed = false
        core.emerge_area(at(origin, {-15, 0, 0}), at(origin, {15, 6, 25}),
            function(_, action, remaining)
                failed = failed or action == core.EMERGE_CANCELLED or action == core.EMERGE_ERRORED
                if remaining ~= 0 then return end
                placing = false
                if failed then
                    core.chat_send_player(name, "SEB placement stopped because the map could not load.")
                    return
                end
                local obstruction = find_obstruction(origin, name)
                if obstruction then
                    core.chat_send_player(name, "SEB placement stopped at " ..
                        core.pos_to_string(obstruction) .. ". Use an empty, unprotected site.")
                    return
                end
                build(origin)
                storage:set_string("origin", core.pos_to_string(origin))
                core.chat_send_player(name, "SEB placed. Use /weve_seb_points for report coordinates.")
            end)
        return true, "Checking the SEB site..."
    end,
})

local function placed_origin()
    return core.string_to_pos(storage:get_string("origin"))
end

core.register_chatcommand("weve_seb_points", {
    description = "List SEB stops and their world coordinates",
    func = function()
        local origin = placed_origin()
        if not origin then return false, "SEB has not been placed in this world." end
        local lines = {}
        for _, poi in ipairs(pois) do
            lines[#lines + 1] = poi.id .. " " .. poi.title .. "  " ..
                core.pos_to_string(at(origin, poi.arrival))
        end
        return true, table.concat(lines, "\n")
    end,
})

core.register_chatcommand("weve_seb_visit", {
    params = "<P05|P06|P07|P08>",
    description = "Fast travel to a Spencer Engineering Building stop",
    func = function(name, param)
        local origin = placed_origin()
        local player = core.get_player_by_name(name)
        if not origin or not player then return false, "SEB is unavailable." end
        for _, poi in ipairs(pois) do
            if poi.id == param:match("^%s*(.-)%s*$"):upper() then
                local pos = at(origin, poi.arrival)
                player:set_pos(pos)
                show_stop(player, poi)
                return true, poi.id .. " " .. poi.title
            end
        end
        return false, "Choose P05, P06, P07 or P08. Use /weve_seb_points to list them."
    end,
})

-- Campus layout integration: update the existing stops after relocation.
function weve_seb_relocate_origin(origin)
    storage:set_string("origin", core.pos_to_string(origin))
end

