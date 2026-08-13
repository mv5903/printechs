// ============================================================
// assembly.scad — view only, not a printable part.
//
// Everything in place, plus mock-ups of the bought components so
// collisions show up here rather than on the bench. The mocks are
// nominal blocks, not models of real boards.
//
//   openscad scad/assembly.scad
// ============================================================

include <housing.scad>
use <drive_wheel.scad>

housing_body();
translate([0, -wall, 0]) back_plate();

// Drive wheel, on the shaft, hard against the front face.
color("Goldenrod")
    translate([cx(), wheel_y0, shaft_z])
        rotate([-90, 0, 0])
            drive_wheel();

// Chain keeper, over the bottom of the wheel.
color("SkyBlue")
    translate([cx(), wheel_y0, shaft_z])
        rotate([-90, 0, 0])
            difference() {
                chain_keeper();
                keeper_screw_clearance();
            }

// Chain: the wrapped arc plus the two runs rising to the headrail.
color("Silver") translate([cx(), wheel_y0 + wheel_h / 2, shaft_z]) {
    for (i = [0 : n_pockets - 1])
        rotate([-90, 0, 0])
            rotate([0, 0, i * 360 / n_pockets])
                translate([pitch_r, 0, 0])
                    sphere(r = bead_r);
    for (s = [-1, 1], i = [1 : 12])
        translate([s * pitch_r, 0, i * bead_pitch])
            sphere(r = bead_r);
}

// Motor mock: body, tab plate, shaft.
color("DimGray") translate([cx(), motor_face_y, motor_z]) {
    rotate([90, 0, 0]) cylinder(h = motor_body_h, d = motor_body_d);
    translate([0, -motor_tab_t, 0])
        cube([motor_tab_span + 8, motor_tab_t, 7], center = true);
}

// Boards.
color("ForestGreen") {
    board_mock(esp_pos, esp_w, esp_l, esp_clear_h);
    board_mock(drv_pos, drv_w, drv_l, drv_clear_h);
    board_mock(usb_pos, usb_brk_l, usb_brk_w, 4);
}

// Acrylic pane.
color("LightCyan", 0.35)
    translate([cx(), in_y1 - acrylic_t, (window_z0 + window_z1) / 2])
        cube([window_w + 2 * acrylic_rebate, acrylic_t,
              window_z1 - window_z0 + 2 * acrylic_rebate], center = true);

module board_mock(pos, bw, bh, clear) {
    translate([cx() + pos[0], wall, pos[1]])
        cube([bw, clear, bh]);
}
