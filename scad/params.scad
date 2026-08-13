// ============================================================
// params.scad — shared parameters for all parts
//
// EDIT THIS FILE, not the geometry files.
// Everything downstream derives from these numbers.
// ============================================================


// ---- CHAIN ----------------------------------------------------
// !! PLACEHOLDER VALUES !! Measure your actual chain and replace.
// Method: lay 10 beads against a ruler, measure end to end,
// divide by 10. That cancels most of your reading error.

bead_diameter = 3.0;   // width of a single bead
bead_pitch    = 4.0;   // centre-to-centre spacing between beads
chain_is_metal = false; // metal chains want slightly tighter pockets


// ---- DRIVE WHEEL ----------------------------------------------

n_pockets = 16;        // beads engaged around the wheel.
                       // More = bigger wheel = more torque, less speed.
                       // Fewer = smaller wheel, faster, less grip.

pocket_clearance = chain_is_metal ? 0.15 : 0.25;
                       // how much bigger the pocket is than the bead.
                       // Too tight: chain binds. Too loose: skips.
                       // This is the number you will tune first.

flange_height  = 1.6;  // side walls that stop the chain walking off
flange_extra_r = 2.2;  // how far flanges stick out past the pockets
channel_extra  = 0.6;  // extra width in the bead channel


// ---- MOTOR SHAFT (28BYJ-48) -----------------------------------
// Stock 28BYJ-48: 5mm shaft, flats on both sides, 3mm across flats.

shaft_diameter    = 5.0;
shaft_across_flats = 3.0;
shaft_clearance   = 0.15;  // printer-dependent. Raise if it won't fit,
                           // lower if it spins on the shaft.
shaft_bore_depth  = 8.0;   // how far up the wheel the bore goes

use_set_screw   = false;   // adds a radial M3 hole through the hub
set_screw_dia   = 3.0;


// ---- PRINT ----------------------------------------------------

$fn = 64;              // curve smoothness. 64 for real exports,
                       // drop to 24 while iterating if preview lags.


// ---- DERIVED (don't edit) -------------------------------------

bead_r      = bead_diameter / 2;
pocket_r    = bead_r + pocket_clearance;
pitch_r     = bead_pitch / (2 * sin(180 / n_pockets));
channel_h   = bead_diameter + channel_extra;
flange_r    = pitch_r + flange_extra_r;
wheel_h     = channel_h + 2 * flange_height;
