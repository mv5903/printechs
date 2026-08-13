// ============================================================
// housing.scad — module library for the enclosure.
//
// No top-level geometry here. The printable parts are the thin
// wrappers housing_body.scad, back_plate.scad and cord_guide.scad,
// so `make` gets one STL per file.
//
// Coordinates: x = 0 at the left face, y = 0 at the back face (the
// one against the casing), z = 0 at the base. The box centreline
// is case_w/2 — cx() below, used everywhere.
//
// Front face, bottom to top: button, acrylic window, then the
// drive wheel on the outside with the motor directly behind it.
// The chain rises off the top of the wheel to the headrail.
//
// The front face is structural and NOT removable: the motor hangs
// off it. The part that comes off for servicing is the back plate,
// which stays screwed to the window casing.
// ============================================================

include <params.scad>

function cx() = case_w / 2;


// ---- BODY -----------------------------------------------------

// Order matters: hollow the shell FIRST, then add the interior
// furniture, then cut the holes. Adding the bosses and nests
// before subtracting the cavity deletes every one of them — they
// live inside the volume the cavity removes.
module housing_body() {
    difference() {
        union() {
            difference() {
                shell();
                cavity();
            }
            motor_bosses();
            keeper_bosses();
            back_plate_bosses();
            glazing_frame();
            pcb_nest(esp_pos, esp_w, esp_l);
            pcb_nest(drv_pos, drv_w, drv_l);
            pcb_nest(usb_pos, usb_brk_l, usb_brk_w);
        }
        shaft_hole();
        hub_recess_cut();
        motor_screw_holes();
        keeper_screw_holes();
        window_aperture();
        button_hole();
        usb_port_hole();
    }
}


module shell() {
    cube([case_w, case_d, case_h]);
}


// Interior, open at the back — that face is the back plate's job.
module cavity() {
    translate([wall, -1, wall])
        cube([case_w - 2 * wall, in_y1 + 1, case_h - 2 * wall]);
}


// One hole for the shaft and the motor's raised collar together.
// The collar passes through rather than getting its own counterbore
// — one less feature to mismeasure on a motor nobody has in hand.
module shaft_hole() {
    translate([cx(), case_d - wall - 1, shaft_z])
        rotate([-90, 0, 0])
            cylinder(h = wall + 2, r = motor_boss_d / 2 + 0.5);
}


// Small disc of thinner wall around the shaft, cut from the
// outside. Nothing when hub_face_t == wall, which is the default.
// It buys shaft length for a taller wheel at the cost of the same
// amount of chain clearance — see params.scad.
module hub_recess_cut() {
    if (hub_recess > 0)
        translate([cx(), case_d - hub_recess, shaft_z])
            rotate([-90, 0, 0])
                cylinder(h = hub_recess + 1, r = hub_recess_r);
}


// ---- MOTOR MOUNT ----------------------------------------------
// The motor's tab plate lies flat against the inside of the front
// wall. Screws come from the front, through the wall, through the
// tabs, into these bosses standing behind them. The bosses cannot
// sit between wall and tab, so they start at the back of the tab
// plate and run rearward.

module motor_bosses() {
    for (s = [-1, 1])
        translate([cx() + s * motor_tab_span / 2, wall, motor_z])
            rotate([-90, 0, 0])
                cylinder(h = in_y1 - wall - motor_tab_t,
                         r = boss_d / 2);
}


module motor_screw_holes() {
    for (s = [-1, 1])
        translate([cx() + s * motor_tab_span / 2, -1, motor_z])
            rotate([-90, 0, 0]) {
                cylinder(h = case_d + 2, r = boss_screw_d / 2);
                // clearance where it passes the wall and the tab
                translate([0, 0, in_y1 - motor_tab_t + 1])
                    cylinder(h = wall + motor_tab_t + 1,
                             r = motor_tab_hole_d / 2);
            }
}


// ---- KEEPER MOUNT ---------------------------------------------
// Two bosses behind the front face, on the horizontal through the
// shaft, outboard of where the chain runs rise.

module keeper_bosses() {
    for (s = [-1, 1])
        translate([cx() + s * keeper_boss_x, in_y1 - 6, shaft_z])
            rotate([-90, 0, 0])
                cylinder(h = 6, r = boss_d / 2);
}


module keeper_screw_holes() {
    for (s = [-1, 1])
        translate([cx() + s * keeper_boss_x, in_y1 - 7, shaft_z])
            rotate([-90, 0, 0])
                cylinder(h = 6 + wall + 2, r = boss_screw_d / 2);
}


// ---- FRONT FACE FEATURES --------------------------------------

// Plain rectangular aperture. No rebate cut into the wall — at
// 2.4mm of wall and 2mm of acrylic there is only 0.4mm of lip
// left, which would snap off. The sheet is cut oversize by
// acrylic_rebate all round and sits against the inside of the
// wall, where the aperture itself is the lip: it cannot fall out
// forwards. glazing_frame() locates it against sliding.
module window_aperture() {
    h = window_z1 - window_z0;
    translate([cx(), case_d - wall / 2, window_z0 + h / 2])
        cube([window_w, wall + 2, h], center = true);
}


// Raised frame on the inside, a sheet's thickness proud, forming
// a shallow pocket the acrylic drops into. Double-sided tape or a
// bead of silicone in the pocket is what actually retains it.
module glazing_frame() {
    h = window_z1 - window_z0;
    t = 1.6;
    ow = window_w + 2 * acrylic_rebate + 0.6;
    oh = h + 2 * acrylic_rebate + 0.6;
    translate([cx(), in_y1 - (acrylic_t + 0.4), window_z0 + h / 2])
        rotate([-90, 0, 0])
            linear_extrude(acrylic_t + 0.4)
                difference() {
                    square([ow + 2 * t, oh + 2 * t], center = true);
                    square([ow, oh], center = true);
                }
}


module button_hole() {
    translate([cx() + button_x, case_d - wall - 1, button_z])
        rotate([-90, 0, 0])
            cylinder(h = wall + 2, r = button_hole_d / 2);
}


// Power in through the base, so the cord runs straight down the
// wall rather than looping out of a side.
module usb_port_hole() {
    translate([cx() - usb_port_w / 2, wall + 1, -1])
        cube([usb_port_w, usb_port_h, wall + 2]);
}


// ---- INTERIOR FURNITURE ---------------------------------------

// Boards drop into a low open frame rather than screwing to posts.
// The hole patterns on these modules vary between sellers and half
// of them have none at all. Foam tape in the bottom of the nest
// holds the board and damps a little vibration.
module pcb_nest(pos, bw, bh) {
    t = 1.6;
    n = 3.0;   // how far the frame stands off the back wall
    translate([cx() + pos[0] - t, wall, pos[1] - t])
        difference() {
            cube([bw + 2 * t, n, bh + 2 * t]);
            translate([t, -1, t]) cube([bw, n + 2, bh]);
        }
}


// Four bosses the back plate screws into.
function bp_boss() = [cx() - 7, 8, case_h - 8];

module back_plate_bosses() {
    for (sx = [-1, 1], sz = [1, 2])
        translate([cx() + sx * bp_boss()[0], 0, bp_boss()[sz]])
            rotate([-90, 0, 0])
                cylinder(h = 8, r = boss_d / 2);
}


module back_plate_screw_positions() {
    for (sx = [-1, 1], sz = [1, 2])
        translate([cx() + sx * bp_boss()[0], 0, bp_boss()[sz]])
            children();
}


// ---- BACK PLATE -----------------------------------------------
// Stays on the casing. The body lifts off it for servicing.
// Modelled lying in its own print orientation, y = 0..wall.

module back_plate() {
    difference() {
        cube([case_w, wall, case_h]);
        back_plate_screw_positions()
            rotate([-90, 0, 0])
                translate([0, 0, -1])
                    cylinder(h = wall + 2, r = boss_screw_d / 2 + 0.4);
        mounting_slots();
        foam_pocket();
    }
}


// Vertical slots, not round holes. This is the chain tensioner:
// slacken the two screws, slide the whole assembly down until the
// slack is out of the chain, nip them up. That tension is what
// keeps the chain seated in the pockets.
module mounting_slots() {
    for (sz = [0, 1])
        translate([cx(),
                   -1,
                   sz == 0 ? slot_inset + slot_travel / 2
                           : case_h - slot_inset - slot_travel / 2])
            rotate([-90, 0, 0])
                hull()
                    for (dz = [-slot_travel / 2, slot_travel / 2])
                        translate([0, dz, 0])
                            cylinder(h = wall + 2, r = slot_w / 2);
}


// Recess so the EPDM tape sits flush and the plate cannot rock on
// it. Mounting rigidly turns the window frame into a speaker cone.
module foam_pocket() {
    translate([6, -1, 6])
        cube([case_w - 12, foam_recess + 1, case_h - 12]);
}


// ---- CHAIN KEEPER ---------------------------------------------
// A slim band outside the flanges over the bottom of the wheel,
// on two legs that bolt to the front face. Radially thin and
// arc-limited on purpose: the wheel and the seated beads stay
// visible, which is the whole point of leaving them outside.
//
// Modelled in the wheel's own frame — wheel axis along Z, origin
// on the axis — then stood up by cord_guide.scad for printing.

module chain_keeper() {
    union() {
        keeper_band();
        for (s = [-1, 1]) keeper_leg(s);
    }
}


module keeper_band() {
    rotate([0, 0, 180 + keeper_wrap / 2])
        rotate_extrude(angle = keeper_wrap)
            translate([keeper_r0, 0])
                square([keeper_t, wheel_h]);
}


// Leg runs from the end of the arc out to its mounting boss and
// back to the front face.
module keeper_leg(s) {
    a = 180 + keeper_wrap / 2;
    end = [cos(s > 0 ? -a : a) * (keeper_r0 + keeper_t / 2),
           sin(s > 0 ? -a : a) * (keeper_r0 + keeper_t / 2)];
    hull() {
        translate([end[0], end[1], 0])
            cylinder(h = wheel_h, r = keeper_t);
        translate([s * keeper_boss_x, 0, 0])
            cylinder(h = wheel_h, r = keeper_leg_w / 2);
    }
}


module keeper_screw_clearance() {
    for (s = [-1, 1])
        translate([s * keeper_boss_x, 0, -1])
            cylinder(h = wheel_h + 2, r = boss_screw_d / 2 + 0.5);
}
