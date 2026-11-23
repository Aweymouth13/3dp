/*
Husky N2W772472W4B wire deck cover tile

Nominal wire-deck area: 72 x 24 in = 1828.8 x 609.6 mm
Tile body: 203.2 x 203.2 mm (8 x 8 in)
Layout: 9 columns x 3 rows = 27 identical tiles
Default joints: male tabs on +X/+Y, mating recesses on -X/-Y.

Print with the flat/top face down on the build plate; ribs and joint tabs face up.
No supports. For PLA, use 0.20 mm layers, 4 perimeters, 4 top/bottom layers,
15-25% infill. The ribs stiffen the tile over the wire openings. This is a
leveling surface for printer feet, not a structural shelf or printer frame.
*/

$fn = 24;

// Main dimensions
TILE = 203.2;          // tile body, exact 8 in
BASE = 2.4;            // continuous top skin, mm
RIB_H = 2.0;           // ribs project below skin, mm
RIB_W = 3.2;
RIB_PITCH = 50.8;      // 2 in

// Interlock dimensions
TAB_DEPTH = 6.0;
TAB_BASE_W = 18.0;
TAB_TIP_W = 12.0;
CLEARANCE = 0.30;       // XY fit clearance; adjust after a small fit sample if desired

// Edge switches: default prints the repeated interior tile.
// Set any to 0 to remove that edge feature for an outer-boundary tile.
MALE_EAST = 1;
MALE_NORTH = 1;
FEMALE_WEST = 1;
FEMALE_SOUTH = 1;

// Raised male tabs on the east edge, in plan view.
module male_east(cy) {
    linear_extrude(height=BASE)
        polygon(points=[
            [TILE-0.1, cy-TAB_BASE_W/2],
            [TILE-0.1, cy+TAB_BASE_W/2],
            [TILE+TAB_DEPTH, cy+TAB_TIP_W/2],
            [TILE+TAB_DEPTH, cy-TAB_TIP_W/2]
        ]);
}

module male_north(cx) {
    rotate([0,0,90])
        translate([0,-TILE,0]) male_east(cx);
}

// Female slots have a little clearance and open to the outside edge.
module female_west(cy) {
    linear_extrude(height=BASE+0.2)
        polygon(points=[
            [-0.1, cy-(TAB_BASE_W/2+CLEARANCE)],
            [-0.1, cy+(TAB_BASE_W/2+CLEARANCE)],
            [TAB_DEPTH+CLEARANCE, cy+(TAB_TIP_W/2+CLEARANCE)],
            [TAB_DEPTH+CLEARANCE, cy-(TAB_TIP_W/2+CLEARANCE)]
        ]);
}

module female_south(cx) {
    rotate([0,0,90])
        translate([0,-TILE,0]) female_west(cx);
}

module tile_solid() {
    difference() {
        union() {
            cube([TILE,TILE,BASE]);
            if (MALE_EAST)
                for (f=[1/3,2/3]) male_east(TILE*f);
            if (MALE_NORTH)
                for (f=[1/3,2/3]) male_north(TILE*f);
        }
        if (FEMALE_WEST)
            for (f=[1/3,2/3]) female_west(TILE*f);
        if (FEMALE_SOUTH)
            for (f=[1/3,2/3]) female_south(TILE*f);
    }
}

module underside_ribs() {
    // Ribs are modeled on the opposite side of the flat face. Print the flat face on the bed;
    // when installed, turn the tile over so these ribs face down against the wire shelf.
    for (x=[RIB_PITCH:RIB_PITCH:TILE-RIB_PITCH])
        translate([x-RIB_W/2,0,BASE-0.02]) cube([RIB_W,TILE,RIB_H+0.02]);
    for (y=[RIB_PITCH:RIB_PITCH:TILE-RIB_PITCH])
        translate([0,y-RIB_W/2,BASE-0.02]) cube([TILE,RIB_W,RIB_H+0.02]);
}

union() {
    tile_solid();
    underside_ribs();
}
