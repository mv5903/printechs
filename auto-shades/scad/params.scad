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
shaft_length      = 10.0;  // how far the shaft stands off the motor
                           // face. Nominal for a stock 28BYJ-48 —
                           // measure yours. Only matters for the set
                           // screw, which has to land on shaft and
                           // not past the end of it.
shaft_clearance   = 0.15;  // printer-dependent. Raise if it won't fit,
                           // lower if it spins on the shaft.

shaft_bore_through = true; // Bore straight through the wheel.
                           // Deliberate: the wheel is only ~7mm tall
                           // and the 28BYJ-48 shaft is ~10mm, so a
                           // through bore takes all the engagement
                           // available. It also removes the ceiling
                           // the printer would otherwise have to
                           // bridge over the bore.
shaft_bore_depth  = 8.0;   // how far up the wheel the bore goes.
                           // ONLY used when shaft_bore_through=false.
                           // Clamped to wheel_h — see bore_depth below.

use_set_screw   = false;   // adds a hub boss on top with a radial
                           // set screw through it. See the hub boss
                           // note below for why it can't just be a
                           // hole through the wheel body.
set_screw_dia   = 2.5;     // 2.5 for an M3 screw cutting its own
                           // thread in PLA. Use 3.0 only if you are
                           // tapping it or fitting a heat-set insert.

// ---- HUB BOSS (only generated when use_set_screw = true) -------
// A set screw cannot pass through the wheel body. The bead pockets
// ring the entire circumference at mid-height, and the perpendicular
// distance from a pocket centre to the best-possible screw axis
// works out to pitch_r * sin(180/n_pockets) — which reduces to
// exactly bead_pitch/2, no matter how many pockets there are. A
// clear path would need bead_pitch/2 > pocket_r + set_screw_dia/2;
// at 4mm pitch that is 2.0mm of room for a 3.25mm requirement. So
// the screw goes in a boss stacked above the chain channel instead,
// where there is nothing to hit.

hub_boss_h = 4.0;          // kept short on purpose: the screw sits at
                           // mid-boss, and going taller walks it off
                           // the end of a 10mm shaft. See the
                           // set-screw warning in drive_wheel.scad.
hub_boss_r = 5.0;          // leaves ~2.3mm of wall around the bore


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

// Overall height, including the hub boss when it is generated.
total_h     = wheel_h + (use_set_screw ? hub_boss_h : 0);

// Bore depth actually used. Clamped so a depth larger than the part
// can't silently masquerade as an adjustable value — at 3mm beads
// the wheel is 6.8mm tall and the stated 8.0mm was already a
// through bore whether or not that was intended.
bore_depth  = shaft_bore_through ? total_h
                                 : min(shaft_bore_depth, total_h);

// Heading for the set screw, measured from +X. It bears on one of
// the shaft's flats rather than the round part — a screw tip on a
// curved surface cams sideways and leaves the wheel eccentric on
// the shaft. The flats face +/-Y, so 90 is dead centre of one.
set_screw_angle = 90;

// Height of the screw axis. Sits as LOW in the boss as it can
// rather than centred in it: the wheel already eats 6.8 of the
// shaft's 10mm, so there is only ~3.2mm of shaft above the top
// flange to aim at, and a centred screw in any usable boss height
// overshoots it. Riding low also keeps boss height a free variable
// — make the boss taller for grip without breaking the fit.
set_screw_inset = 0.4;     // wall between top flange and screw hole
set_screw_z     = wheel_h + set_screw_dia / 2 + set_screw_inset;

// Shaft left above the hole. Negative means the screw would close
// on an empty bore; drive_wheel.scad warns on it.
set_screw_head  = shaft_length - (set_screw_z + set_screw_dia / 2);
