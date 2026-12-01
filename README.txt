3351 Project - TEB

INSTALL
1. Close Luanti.
2. Copy the folder "3351 Project - TEB" into:
   C:\Users\shawn\AppData\Roaming\Minetest\worlds
3. Open Luanti and select "3351 Project - TEB".
4. Enter /campus_teb_visit to reach the TEB courtyard entrance.
   Alternatively: /teleport -65,10,15

Your original "3351 Project" is unchanged. The new world already contains
TEB and the relocated SEB; no build command is needed.

LAYOUT
ACEB retains its existing nodes and orientation. TEB runs parallel to it,
across a landscaped courtyard. SEB is placed at the courtyard end.
TEB occupies x=-99..-10, z=20..43, with its main floor at y=9.
SEB's new origin is (-117,9,-15); its original POIs and visit commands
are preserved, with updated world coordinates.

REFERENCE AND LIMITS
The supplied four images guided TEB's beige masonry, narrow vertical
windows, facade fins, glass connector, two roof levels and rooftop ducts.
Dimensions and interiors are approximate; no surveyed dimensions were
provided. The interior has floors, corridors, offices and stair flights.
The scale and spacing accommodate the existing ACEB build.

MODS
Both mods are included in the world's worldmods directory. Keep them there.
world.mt explicitly selects worldmods/weve_seb, which includes the SEB
relocation integration. The global weve_seb mod was not changed.
The campus_teb build command is specific to this source world and is
already marked complete. Do not use it on unrelated worlds.

VALIDATION
Both the original copy and completed copy loaded in Luanti 5.17.0 without
engine errors. 102000 nodes in ACEB's region were compared by node name
and orientation and matched. SEB's stored origin was verified.
Campus-preview.png is an isometric rendering of actual saved world nodes,
not an in-game screenshot. Walking through the result is still recommended.
