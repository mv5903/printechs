// ============================================================
// params.scad — shared parameters for all parts
//
// EDIT THIS FILE, not the geometry files.
// Everything downstream derives from these numbers.
// ============================================================


// ---- CHAIN ----------------------------------------------------
// Measured 2026-12-07 on the real chain (nickel-plated steel ball
// chain, roller-shade clutch).
//   pitch: 62mm over 10 pitches on a ruler -> 6.2mm. Trustworthy.
//   bead:  4.0mm by eye/ruler, but a photo puts it at ~0.70x the
//          pitch (~4.3mm) and ~0.54x the 8mm stop bead. Most likely
//          the common 4.5/6.0 roller chain. !! Confirm with calipers
//          before printing — pocket fit is sensitive to ~0.2mm.
// Specials on the loop: two 8mm stop beads (removable — pry open)
// and a 16mm x 6mm breakaway safety connector. None of them can
// pass the drive wheel; see docs for how the loop is arranged.

bead_diameter = 4.0;   // width of a single bead (unconfirmed, see above)
bead_pitch    = 6.2;   // centre-to-centre spacing between beads
chain_is_metal = true;  // metal chains want slightly tighter pockets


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


// ---- COMPONENTS -----------------------------------------------
// Nominal catalogue sizes. Every one of these should be replaced
// with a caliper reading of the part you actually received —
// "28BYJ-48" and "ESP32-C3 SuperMini" are both names covering
// several slightly different boards.

// 28BYJ-48 stepper. The shaft is NOT on the body axis; it sits
// motor_shaft_offset off centre, which is why the motor body
// hangs below the wheel rather than behind it.
motor_body_d       = 28.0;
motor_body_h       = 19.0;  // axial, excluding the wire connector
motor_shaft_offset = 8.0;   // shaft axis to body axis
motor_tab_span     = 35.0;  // centre to centre of the two tab holes
motor_tab_hole_d   = 4.2;
motor_tab_t        = 0.8;   // tab plate thickness
motor_boss_d       = 9.0;   // raised ring around the shaft
motor_boss_h       = 1.5;   // how far that ring stands proud, which
                            // is also how far it holds the wheel off
                            // the motor face
motor_connector_h  = 6.0;   // wire connector sticking off the back

// ESP32-C3 SuperMini
esp_l              = 22.5;
esp_w              = 18.0;
esp_clear_h        = 6.0;   // PCB plus the tallest component

// TMC2209 stepper driver module
drv_l              = 20.0;
drv_w              = 15.0;
drv_clear_h        = 12.0;  // heatsink and pin headers

// USB-C breakout, 5V in. Deliberately a separate board rather
// than feeding everything through the ESP32's own USB port —
// two coils at ~250mA each is more current than a SuperMini's
// USB traces and protection diode are meant to carry.
usb_brk_l          = 13.0;
usb_brk_w          = 10.0;
usb_port_w         = 9.5;   // the connector opening itself
usb_port_h         = 3.6;

// 12mm panel-mount momentary button
button_hole_d      = 12.2;
button_depth       = 12.0;  // clearance needed behind the panel


// ---- HOUSING --------------------------------------------------
// One box. Motor at the top with the drive wheel exposed outside
// it, electronics below behind an acrylic window, single USB-C
// cord out of the bottom.
//
// The front face is part of the body, not a removable lid: the
// motor mounts to it, so a front lid would pull the motor off
// with it. The removable piece is the back plate, which stays
// screwed to the window casing while the body lifts away.

wall               = 2.4;   // 6 perimeters at 0.4mm. The screw
                            // bosses are what crack, not the walls,
                            // but thin walls make bad bosses.

case_w             = 48.0;
case_h             = 84.0;
case_d             = 30.0;  // wall + motor body + connector + wall

shaft_z            = 75.0;  // wheel axis height, from the bottom.
                            // As high as the motor body allows —
                            // everything above it is chain, and any
                            // front face above it is something for
                            // the chain to rub on. The ceiling is
                            // case_h - wall - (motor_body_d/2 -
                            // motor_shaft_offset).

// Thickness of the front wall in a small disc right around the
// shaft, separate from the rest of the wall. This is the only
// adjustment available when the wheel is too tall for the shaft:
// thinning it here moves the wheel back and buys exactly that
// much shaft. It is not free — it costs the same millimetres of
// chain clearance, since the chain sits flange_height in front of
// wherever the wheel's back face lands. At the placeholder 3.0/4.0
// chain there is no need for it. At 4.5/6.0 the wheel is 8.3mm
// against 7.6mm of shaft, and hub_face_t = 1.7 is the value that
// satisfies both ends: 8.3mm of shaft freed, 0.9mm of chain
// clearance left. Verified. Do not go to 1.2 chasing more shaft —
// that drops the chain to 0.4mm off the face and housing_body
// will tell you so.
hub_face_t         = wall;
hub_recess_r       = motor_boss_d / 2 + 4;

// NO WHEEL RECESS anywhere else. Worth stating outright, because
// sinking the whole wheel into the front face is the obvious first
// instinct and it cannot be done: the shaft is 10mm, the front
// wall takes 2.4 of it and the wheel takes 6.8, leaving 0.8mm.
// There is no depth to recess into. The wheel sits flat against
// the outside of the front face and the chain clears that face by
// flange_height — the flanges are the spacer.
//
// The same budget rules out the set-screw wheel here: its hub boss
// needs 10.8mm of shaft past the wall and only 7.6mm exists. This
// housing is press-fit only.

// Acrylic window
window_w           = 34.0;
window_z0          = 16.0;
window_z1          = 48.0;
acrylic_t          = 2.0;
acrylic_rebate     = 2.0;   // how far the lip overlaps the sheet

button_x           = 0;
button_z           = 9.0;

// Back plate mounting slots. Vertical so the whole assembly can
// slide up and down to tension the chain before the screws are
// nipped up — see CLAUDE.md on why that tension is the retention.
slot_w             = 4.5;   // #8 shank clearance
slot_travel        = 12.0;  // how far it can slide
slot_inset         = 7.0;   // from the plate edge
foam_recess        = 1.0;   // pocket for EPDM isolation tape

// Chain keeper. Rides just outside the flanges over the bottom of
// the wheel. Insurance only — wrap and tension are what actually
// hold the chain in the pockets.
keeper_gap         = 0.5;   // clearance outside the flanges
keeper_t           = 2.0;   // radial thickness
keeper_wrap        = 150;   // arc covered, degrees, centred on the
                            // bottom of the wheel
keeper_leg_w       = 8.0;

// Interior screw bosses. Screws go in from the front face, through
// the wall, and thread into a boss standing behind it — a 2.4mm
// wall has no thread depth of its own.
boss_d             = 7.0;
boss_screw_d       = 2.9;   // M3 self-tapping into PLA

// Board positions on the back wall, as [x offset from centre, z].
esp_pos            = [-19.5, 20.0];
drv_pos            = [  4.0, 20.0];
usb_pos            = [ -6.5,  2.4];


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

// ---- HOUSING DERIVED ------------------------------------------

// Interior envelope, in the same outer coordinates as the body:
// x centred on 0, y from 0 at the back face, z from 0 at the base.
in_x        = case_w / 2 - wall;
in_y0       = wall;
in_y1       = case_d - wall;
in_z0       = wall;
in_z1       = case_h - wall;

// Motor body centre. Sits below the shaft by the shaft offset.
motor_z      = shaft_z - motor_shaft_offset;

// Highest the shaft can go before the motor body fouls the lid.
shaft_z_max  = case_h - wall - (motor_body_d / 2 - motor_shaft_offset);

// Where the wheel ends up along Y: against the outside of the hub
// face, which is the front wall unless hub_face_t has been thinned.
hub_recess   = wall - hub_face_t;
motor_face_y = in_y1;
wheel_y0     = case_d - hub_recess;
wheel_y1     = wheel_y0 + wheel_h;

// Shaft left over once the hub face has taken its cut, and what is
// left between the chain and the front face after the same trade.
shaft_free   = shaft_length - hub_face_t;
chain_gap    = flange_height - hub_recess;

// Keeper: outside the flanges, close enough that a bead cannot
// climb the pocket_r it would need to escape.
keeper_r0    = flange_r + keeper_gap;
keeper_r1    = keeper_r0 + keeper_t;
keeper_slack = keeper_r0 - (pitch_r + bead_r);  // how far a bead can
                                                // lift before the
                                                // keeper stops it
keeper_boss_x = pitch_r + bead_r + 2.0 + boss_d / 2;

// The chain leaves the wheel tangentially at +/-pitch_r and rises
// past the front face.
chain_run_x  = pitch_r;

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
