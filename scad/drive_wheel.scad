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
    }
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

    translate([0, 0, -0.1])
        intersection() {
            cylinder(h = shaft_bore_depth + 0.1, r = r);
            translate([-r, -hw, 0])
                cube([2 * r, 2 * hw, shaft_bore_depth + 0.1]);
        }
}


module set_screw_hole() {
    translate([0, 0, wheel_h / 2])
        rotate([0, 90, 0])
            cylinder(h = flange_r + 1, r = set_screw_dia / 2);
}


// ---- SANITY OUTPUT --------------------------------------------
// Printed to the console on every render. Watch these numbers
// when you change parameters.

echo(str("pitch radius:   ", pitch_r, " mm"));
echo(str("outer diameter: ", flange_r * 2, " mm"));
echo(str("total height:   ", wheel_h, " mm"));
echo(str("pocket radius:  ", pocket_r, " mm"));
echo(str("chain travel per revolution: ",
         n_pockets * bead_pitch, " mm"));
