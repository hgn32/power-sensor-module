// power-sensor-4ch case (OpenSCAD 2021.01+)
//
// Two printed parts: "base" (floor + walls, printed as is) and "lid" (printed upside down).
// One M3 screw per PCB mounting hole, inserted from the underside of the base:
//   base counterbore -> standoff -> PCB hole -> lid tube (blind pilot hole, or a heat-set insert).
//   The lid tubes press the PCB onto the standoffs, so the same 4 screws hold the PCB and the lid.
//   Screw: M3 x 16 pan head.
//
// Coordinates: X/Y in mm from the PCB's front-left corner. The PCB is 81 x 54 mm.
// KiCad mapping: X = x_kicad, Y = 54 - y_kicad. Y = 0 is the front edge where all cables leave
// (CH1..CH4 jacks and the XIAO USB-C).
//
// Export:
//   openscad -o base.stl -D 'part="base"' power-sensor-case.scad
//   openscad -o lid.stl  -D 'part="lid"'  power-sensor-case.scad

part = "assembly";        // "base" | "lid" | "assembly" (preview with dummy PCB) | "exploded"
led_pipe = true;          // light guide tubes from the lid down to 2 mm above LED1/LED2
insert_holes = false;     // true: 4.0 mm holes in the lid tubes for M3 heat-set inserts, false: 2.6 mm self-tapping
xiao_on_headers = true;   // true: XIAO soldered on 2.54 mm pin headers, false: XIAO soldered flat (castellated)
bus_slot = false;         // true: slot in the rear wall for the stacking bus cable (J2/J3)
$fn = 48;

// ---------------- dimensions ----------------
bw = 81.0;  bh = 54.0;  bt = 1.6;          // PCB
gap = 1.0;                                 // PCB edge to inner wall (jack bodies stick out slightly)
wall = 2.2;
floor_t = 2.0;
standoff_h = 5.0;                          // room for THT leads under the PCB
inner_h = 12.5;                            // free height above the PCB (3296W trimmer ~10 mm, XIAO on headers ~7 mm)
lid_t = 2.0;
lip_h = 2.0;  lip_t = 1.2;  lip_gap = 0.25; // lid skirt that drops inside the walls

pcb_z = floor_t + standoff_h;              // PCB bottom
top_z = pcb_z + bt;                        // PCB top
wall_h = top_z + inner_h;                  // lid rests on the walls here
cx0 = -gap;  cy0 = -gap;  cw = bw + 2 * gap;  ch = bh + 2 * gap;   // cavity
ox0 = cx0 - wall;  oy0 = cy0 - wall;  ow = cw + 2 * wall;  oh = ch + 2 * wall;
corner_r = 3.0;

// ---------------- PCB features (from the KiCad board) ----------------
holes = [[3.5, 3.5], [77.5, 3.5], [3.5, 50.5], [77.5, 50.5]];   // M3 mounting holes
jack_x = [12.5, 24.5, 36.5, 48.5];             // CH1..CH4 (PJ-320D, opening at the front edge)
jack_zc = 2.5;   jack_d = 7.5;                 // bore centre above the PCB; hole lets the plug body in
usb_x = 64.0;                                  // XIAO ESP32C6 USB-C at the front edge
usb_zc = xiao_on_headers ? 5.1 : 2.6;          // header 2.5 + XIAO PCB 1.0 + half the receptacle 1.6
usb_w = 13.0;  usb_h = 7.5;                    // plug overmold clearance
xiao = [55.05, 0.5, 17.9, 21.0];               // XIAO outline (x, y, w, h) for the dummy PCB
trims = [[12.5, 36.5], [24.5, 36.5], [36.5, 36.5], [48.5, 36.5]];   // R9..R12 trimmer centres (dummy PCB only)
leds = [[75.8, 14.8], [75.8, 10.4]];           // LED1 (MCU), LED2 (PWR)
led_hole = 2.6;  led_pipe_od = 4.0;  led_pipe_gap = 2.0;   // light guide: hole, tube OD, tube end above the PCB
bus = [8.0, 24.0];                             // X span of the J2/J3 bus pads at the rear edge

// ---------------- helpers ----------------
module rrect(x, y, w, h, r, hgt) {
    translate([x + r, y + r, 0]) linear_extrude(hgt) offset(r) square([w - 2 * r, h - 2 * r]);
}
module front_hole(x, zc, d) {     // horizontal hole through the front wall (Y = 0 side)
    translate([x, oy0 - 1, zc]) rotate([-90, 0, 0]) cylinder(d = d, h = wall + gap + 2);
}

// ---------------- base ----------------
module ear(y, side) {        // side = -1 (left wall) or +1 (right wall)
    x0 = side < 0 ? ox0 : ox0 + ow;
    difference() {
        hull() {
            translate([side < 0 ? x0 : x0 - 1, y - 7, 0]) cube([1, 14, 3]);
            translate([x0 + side * 7, y, 0]) cylinder(r = 7, h = 3);
        }
        translate([x0 + side * 7, y, -1]) hull() for (dy = [-1.5, 1.5]) translate([0, dy, 0]) cylinder(d = 4.5, h = 5);
    }
}
module base() {
    difference() {
        union() {
            difference() {
                rrect(ox0, oy0, ow, oh, corner_r, wall_h);
                translate([0, 0, floor_t]) rrect(cx0, cy0, cw, ch, 1.0, wall_h);
            }
            for (h = holes) translate([h[0], h[1], 0]) cylinder(d = 7.5, h = pcb_z);
            for (y = [12, bh - 12]) { ear(y, -1); ear(y, 1); }
        }
        for (h = holes) {
            translate([h[0], h[1], -1]) cylinder(d = 3.4, h = pcb_z + 2);          // M3 clearance
            translate([h[0], h[1], -1]) cylinder(d = 6.2, h = 1 + 3.0);            // head counterbore from below
        }
        // front openings: CT jacks and USB-C
        for (x = jack_x) front_hole(x, top_z + jack_zc, jack_d);
        translate([usb_x - usb_w / 2, oy0 - 1, top_z + usb_zc - usb_h / 2])
            rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(wall + gap + 2) translate([1.5, 1.5]) offset(1.5) square([usb_w - 3, usb_h - 3]);
        // optional rear slot for the stacking bus cable
        if (bus_slot) translate([bus[0], bh, top_z]) cube([bus[1] - bus[0], wall + gap + 2, 4]);
    }
}

// ---------------- lid ----------------
module label(s, x, y, sz = 3.2, ha = "center") {
    translate([x, y, lid_t - 0.6]) linear_extrude(1) text(s, size = sz, halign = ha, valign = "center", font = "Liberation Sans:style=Bold");
}
module lid() {      // modelled in place (bottom face at z = 0), printed upside down
    difference() {
        union() {
            rrect(ox0, oy0, ow, oh, corner_r, lid_t);
            // skirt that sits inside the walls
            translate([0, 0, -lip_h]) difference() {
                rrect(cx0 + lip_gap, cy0 + lip_gap, cw - 2 * lip_gap, ch - 2 * lip_gap, 0.8, lip_h);
                translate([0, 0, -1]) rrect(cx0 + lip_gap + lip_t, cy0 + lip_gap + lip_t, cw - 2 * (lip_gap + lip_t), ch - 2 * (lip_gap + lip_t), 0.5, lip_h + 2);
            }
            // tubes that press the PCB down and take the screws from below
            for (h = holes) translate([h[0], h[1], -inner_h]) cylinder(d = 6.4, h = inner_h + 0.01);
            if (led_pipe) for (l = leds) translate([l[0], l[1], -(inner_h - led_pipe_gap)]) cylinder(d = led_pipe_od, h = inner_h - led_pipe_gap + 0.01);
        }
        // blind pilot holes in the tubes (stop 1 mm below the lid top: no hole on the outside)
        for (h = holes) translate([h[0], h[1], -inner_h - 1]) cylinder(d = insert_holes ? 4.0 : 2.6, h = inner_h + lid_t - 1 + 1);
        // the only through holes: LED light guides
        for (l = leds) translate([l[0], l[1], -inner_h - 1]) cylinder(d = led_hole, h = inner_h + lid_t + 2);
        // engraved labels
        for (i = [0:3]) label(str("CH", i + 1), jack_x[i], 5.0);
        label("USB", usb_x, 5.0, 2.8);
        label("MCU", 72.0, leds[0][1], 2.2, "right");
        label("PWR", 72.0, leds[1][1], 2.2, "right");
        label("POWER SENSOR 4CH", bw / 2, 46.0, 3.0);
        if (bus_slot) label("BUS", (bus[0] + bus[1]) / 2, 50.0, 2.4);
    }
}

// ---------------- dummy PCB for previews ----------------
module dummy_pcb() {
    color("darkgreen") translate([0, 0, pcb_z]) cube([bw, bh, bt]);
    color("silver") for (x = jack_x) translate([x - 3, -0.5, top_z]) cube([6, 12, 5]);
    color("royalblue") for (t = trims) translate([t[0] - 2.4, t[1] - 4.8, top_z]) cube([4.8, 9.5, 10]);
    color("dimgray") translate([xiao[0], xiao[1], top_z + (xiao_on_headers ? 2.5 : 0)]) cube([xiao[2], xiao[3], 1.0]);
    color("silver") translate([usb_x - 4.5, -0.5, top_z + usb_zc - 1.6]) cube([9, 7.5, 3.2]);
    color("white") for (l = leds) translate([l[0] - 1, l[1] - 0.6, top_z]) cube([2, 1.2, 0.8]);
}

// ---------------- output ----------------
if (part == "base") base();
else if (part == "lid") translate([0, 0, lid_t]) rotate([180, 0, 0]) translate([0, -bh, 0]) lid();
else if (part == "assembly") {
    color("whitesmoke") base();
    dummy_pcb();
    color("lightsteelblue", 0.55) translate([0, 0, wall_h]) lid();
}
else if (part == "exploded") {
    color("whitesmoke") base();
    dummy_pcb();
    color("lightsteelblue") translate([0, 0, wall_h + 30]) lid();
}
