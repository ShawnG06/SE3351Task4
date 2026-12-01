local file = assert(io.open(core.get_modpath("weve_tour") .. "/pois.json", "r"))
weve.config = assert(core.parse_json(file:read("*a")))
file:close()
weve.by_id = {}
for _, poi in ipairs(weve.config.pois) do
 assert(type(poi.id) == "string" and not weve.by_id[poi.id], "Duplicate or missing POI ID")
 for _, axis in ipairs({"x", "y", "z"}) do
  assert(type(poi.position[axis]) == "number" and math.abs(poi.position[axis]) < 30000, "Invalid POI coordinate")
 end
 weve.by_id[poi.id] = poi
end
assert(#weve.config.pois == 12, "Expected twelve WEVE destinations")
