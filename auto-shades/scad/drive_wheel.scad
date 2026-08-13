// ============================================================
// drive_wheel.scad — bead-chain sprocket for a 28BYJ-48 stepper
//
// The chain's beads seat in hemispherical pockets around the
// core. The cord between beads rides on the core surface. Two
// flanges stop the chain walking off sideways.
//
// Render:  openscad drive_wheel.scad
// Export:  openscad -o ../stl/drive_wheel.stl drive_wheel.scad
// ============================================================

include <params.scad>

drive_wheel();


// ---- MAIN -----------------------------------------------------

module drive_wheel() {
    difference() {
        wheel_body();
        bead_pockets();
        shaft_bore();
        if (use_set_screw) set_screw_hole();
    }
}


// The core is exactly at pitch radius, so each pocket opens to
// its full width. That matters: if the core were any larger the
// pocket mouth would be narrower than a bead and the chain
// could not seat.
module wheel_body() {
    union() {
        cylinder(h = wheel_h, r = pitch_r);
        cylinder(h = flange_height, r = flange_r);
        translate([0, 0, wheel_h - flange_height])
            cylinder(h = flange_height, r = flange_r);
        if (use_set_screw) hub_boss();
    }
}


// Stacked on top rather than underneath, so every diameter change
// going up is a step inward. Nothing overhangs and the part still
// prints on its flat face with no supports. The motor mounts to
// the bottom face.
module hub_boss() {
    translate([0, 0, wheel_h])
        cylinder(h = hub_boss_h, r = hub_boss_r);
}


module bead_pockets() {
    z = wheel_h / 2;
    for (i = [0 : n_pockets - 1]) {
        rotate([0, 0, i * 360 / n_pockets])
            translate([pitch_r, 0, z])
                sphere(r = pocket_r);
    }
}


// D-shaped bore: a circle with two flats, matching the stock
// 28BYJ-48 shaft. Press fit, no adhesive needed.
module shaft_bore() {
    r  = shaft_diameter / 2 + shaft_clearance;
    hw = shaft_across_flats / 2 + shaft_clearance;

    // Overshoot the bottom face by 0.1 so the cut surface is clean,
    // and the top too when the bore goes all the way through.
    h = bore_depth + (shaft_bore_through ? 0.2 : 0.1);

    translate([0, 0, -0.1])
        intersection() {
            cylinder(h = h, r = r);
            translate([-r, -hw, 0])
                cube([2 * r, 2 * hw, h]);
        }
}


// Radial screw through the hub boss, seating on a shaft flat.
// It sits above the chain channel because there is no radial path
// through the wheel body that misses the bead pockets — see the
// hub boss note in params.scad for the arithmetic.
module set_screw_hole() {
    translate([0, 0, set_screw_z])
        rotate([0, 0, set_screw_angle])
            rotate([0, 90, 0])
                cylinder(h = hub_boss_r + 0.1, r = set_screw_dia / 2);
}


// ---- SANITY OUTPUT --------------------------------------------
// Printed to the console on every render. Watch these numbers
// when you change parameters.

echo(str("pitch radius:   ", pitch_r, " mm"));
echo(str("outer diameter: ", flange_r * 2, " mm"));
echo(str("total height:   ", total_h, " mm"));
echo(str("pocket radius:  ", pocket_r, " mm"));
echo(str("chain travel per revolution: ",
         n_pockets * bead_pitch, " mm"));
echo(str("bore depth:     ", bore_depth, " mm",
         shaft_bore_through ? " (through)" : " (blind)"));
if (use_set_screw) {
    echo(str("hub boss:       +", hub_boss_h, " mm, total height ",
             total_h, " mm, wall at screw ",
             hub_boss_r - (shaft_diameter / 2 + shaft_clearance),
             " mm"));
    echo(str("set screw axis: z = ", set_screw_z, " mm, ",
             set_screw_head, " mm of shaft left above it"));
    if (set_screw_head < 0)
        echo(str("WARNING: set screw sits past the end of a ",
                 shaft_length, " mm shaft — it will tighten onto ",
                 "an empty bore. Reduce set_screw_dia or ",
                 "set_screw_inset, or check shaft_length."));
    if (hub_boss_h < set_screw_dia + set_screw_inset + 0.8)
        echo(str("WARNING: hub_boss_h leaves under 0.8mm of cap ",
                 "above the screw hole — it will print thin and ",
                 "split when tightened."));
}
