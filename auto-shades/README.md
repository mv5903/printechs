# auto-shades

Motorising the existing bead-chain roller shades in a rented
apartment. A wheel grips the shade's own chain and pulls it
exactly as a hand would; the shade's clutch does the real work.
Controlled from Home Assistant as a `cover`. No cloud, no
subscription, nothing on the shade cut or modified.

> **Status (Dec 2026): design pivot, nothing bought yet.**
> The real chain and the real pull force have now been measured,
> and they killed the original 28BYJ-48 design. The CAD in `scad/`
> and the firmware in `esphome/` were built around that motor and
> are **superseded** — kept for reference, not for printing. The
> next step is a bench test of the new drivetrain, below.

## Goals

- **Any position**, not just open/closed — a position slider in HA.
- **As quiet as possible.** It runs in a bedroom.
- **Gentle, adaptive force:** push hard enough to break the shade's
  static friction, then drop to the least effort that keeps it
  moving, and use no power at all when parked.
- **Rental-reversible:** no holes beyond a few screws into the
  window casing, nothing cut on the shade.
- One self-contained unit per window, one cord each, every printed
  part white. Three windows eventually.

## The shade, measured

| What | Value | How |
|---|---|---|
| Chain | Nickel-plated steel ball chain, continuous loop | Photo |
| Pitch (centre to centre) | **6.2 mm** | 62 mm over 10 pitches, ruler |
| Bead diameter | 4.0 mm stated, **~4.3 mm** from photo | Unconfirmed — needs calipers |
| Stop beads | 2 × 8 mm, removable (pry open) | |
| Connector | 16 mm long × 6 mm wide, child-safety breakaway type | |
| **Pull to raise the shade** | **2.74 kg** to break static friction | Coke cans added one at a time to a bag hung on the chain |
| Pull once moving | Lower — once it broke free it kept going on its own | Not measured |

The bead diameter matters more than it looks: the photo puts beads
at ~0.70× the pitch and ~0.54× the 8 mm stop bead, which points to
the common 4.5 × 6.0 roller chain rather than 4.0. Pocket fit is
sensitive to a couple of tenths of a millimetre, so calipers decide
this before anything is printed.

## How it works

- The drive wheel sits at the **bottom of the hanging chain loop**,
  with both runs rising to the clutch in the headrail. Sliding the
  housing down on vertical slots tensions the loop; the resultant of
  the two run tensions presses the chain into the wheel's pockets,
  the way a bicycle chain sits on a chainring.
- The shade's clutch holds the shade wherever it stops, so the motor
  is **de-energised at rest** — silent and cold when parked.
- A stepper gives open-loop position (count steps). The driver's
  load sensing (below) provides stall detection and sensorless
  homing, so it can re-zero itself without an endstop switch.

## Design decisions, and why

### Why not the 28BYJ-48 (the original design)

- Its 64:1 plastic gearbox whirs regardless of how good the driver
  is — fails "quiet".
- At 5 V its ~100 Ω coils (after the bipolar mod) limit current to
  roughly 50 mA by Ohm's law, so the driver has no headroom to add
  force — fails "adaptive force".
- The 64:1 ratio also buries the back-EMF signal the driver uses to
  sense load, so stall detection through it is unreliable.

### Why not a NEMA 17 on its own (direct drive)

Direct drive would be the quietest option, but at a realistic
~0.3 N·m usable torque on a 12 mm wheel radius it delivers
~2.5 kg of pull — **less than the 2.74 kg measured.** A stepper that
is too weak doesn't slow down, it stalls. Ruled out by the
measurement.

### Chosen: NEMA 17 + 5.18:1 planetary gearbox

- Output torque ≈ 0.35 N·m × 5.18 × ~0.9 efficiency ≈ **1.6 N·m**,
  about 10 kg of pull at the wheel. Far more than needed — on purpose.
- **Design target is ~2× the measured force: ~5.5 kg.** That needs
  ~0.86 N·m, about half of what is available, so the motor runs at
  roughly half current. Lower current is quieter and cooler.
- **The driver's current setting is the force ceiling.** Capping it
  at ~5.5 kg means a jam can never pull hard enough to pop the
  breakaway connector or rip screws out of the casing.
- At a sensible chain speed of ~20 mm/s the motor turns at only
  ~60 rpm, where a planetary gearbox is quiet. 5:1 is also a low
  enough ratio for load sensing to still work.
- Costs: some gear noise returns (far less than the 28BYJ-48's),
  hand-pulling the chain gets stiffer but stays possible, and the
  motor + gearbox is ~70 mm long, so the housing will stand ~80–90 mm
  off the casing.
- **Fallback if the gearbox is too loud:** a 3:1 GT2 belt reduction
  instead. Belts are quieter than gears but need their own output
  shaft, two bearings, pulleys and a tensioner.

### 16-pocket wheel (pitch radius 15.9 mm): chordal action

A chain on a sprocket rides a polygon, not a circle, so its speed
pulses once per bead seating — a source of vibration and clicking.
The speed ripple is about `1 − cos(180°/pockets)`:

| Pockets | Ripple |
|---|---|
| 12 | 3.4% |
| 16 | 1.9% |
| 20 | 1.2% |

The gearbox's torque surplus is what makes a bigger, smoother wheel
affordable.

### Driver: TMC2209 over UART

- **StealthChop** — voltage-mode PWM that makes steppers close to
  silent at low speed.
- **UART control** (one extra wire plus a 1 kΩ resistor) so the
  firmware can set current on the fly, instead of a fixed trimpot.
- **StallGuard / CoolStep** — load sensing from back-EMF. Gives
  stall detection, sensorless homing, and automatic current scaling.
- Planned motion profile: start slowly at higher current to break
  static friction, ramp to cruise and drop to a calibrated running
  current, decelerate, then cut power entirely. Cruise speed and
  running current exposed as HA sliders so they can be tuned by ear.

### Power: 15 V from a USB-C PD charger

- A small PD trigger board (CH224K type) asks a USB-C charger for
  15 V. Keeps the one-USB-C-cord-per-window goal while giving the
  driver real voltage headroom.
- **15 V, not 12 V:** under the USB PD power rules, every charger
  rated 27 W or more must offer 15 V; 12 V is optional and many
  chargers skip it.
- **One single-port 30 W charger per window.** Multi-port chargers
  can drop a port below 27 W when they share power, and lose 15 V.
- A small fixed-5 V buck converter feeds the ESP32 in the final unit.

### Stop beads and the connector

- The two stop beads sit close together with the connector between
  them, and each has to reach the clutch from opposite sides at the
  ends of travel. So the stretch of chain carrying all three
  necessarily passes around the bottom of the loop during a full
  stroke — exactly where the wheel sits. Confirmed by hand. An 8 mm
  bead cannot seat in a ~4.5 mm pocket; it would lift or jam the
  chain.
- **Plan:** remove the stop beads. Soft limits in firmware replace
  them, and StallGuard does the homing.
- With no stops, the loop can be re-seated on the clutch so the
  connector lives on the stretch of chain that never reaches the
  wheel. That stretch does pass through the clutch, so **open
  question:** does the connector go through the clutch cleanly when
  pulled slowly by hand?

## Bench test — what to order now

Goal: prove the drivetrain before anything is printed or mounted.
Load test is a string wound on a pulley on the gearbox shaft,
lifting the same bag of cans. One unit only; nothing ×3 yet.

Prices are ballpark, not checked.

| # | Item | Qty | ~Cost | Why |
|---|---|---|---|---|
| 1 | NEMA 17 stepper with **5:1 (5.18:1) planetary gearbox** | 1 | $35–40 | The thing under test |
| 2 | BIGTREETECH TMC2209 v1.3 | 2- or 4-pack | $15–25 | Get a spare — hot-plugging the motor kills them |
| 3 | ESP32-C3 SuperMini, **headers pre-soldered** | 3-pack | $15 | |
| 4 | USB-C PD trigger board, selectable voltage (CH224K type) | 1 pack | $10 | Set to 15 V |
| 5 | 100 µF 35 V electrolytic capacitors | 10-pack | $6 | Across the driver's VM input. Not optional |
| 6 | 1 kΩ resistors (or a resistor kit) | 1 | $6 | Single-wire UART to the driver |
| 7 | Breadboard + jumper wires (M-M and M-F) | 1 kit | $10 | |
| 8 | GT2 40-tooth pulley, **8 mm bore** | 1 | $6 | On the gearbox shaft. 12.7 mm radius, close to the real wheel's, so force numbers carry over. Match the bore to the motor's actual output shaft |
| 9 | Braided fishing line or thin paracord | 1 | $5 | |
| 10 | Digital calipers | 1 | $15 | Bead diameter, gearbox face, shaft — every number in `params.scad` |

About $125 with calipers.

**Already on hand:** the MacBook's USB-C charger (offers 15 V) for
the bench; a USB cable from the Mac to power, flash and log the ESP32
(so no buck converter on the bench); a clamp to hold the motor to a
table edge; a multimeter to confirm the trigger really outputs 15 V
before connecting anything.

**Not yet:** buck converters, 30 W chargers, buttons, acrylic,
foam, screws, or anything in threes — all of that waits on the
bench passing.

### What the bench has to show

1. **Force** — lifts the 2.74 kg bag, then ~5.5 kg (water jugs).
   Tune current down to the least that does it with margin.
2. **Noise** — gearbox at ~60 rpm, at that current, in a quiet room.
   This is where gearbox vs belt gets decided.
3. **Stall detection** — grab the string mid-lift; StallGuard has to
   catch it every time and stop.
4. **Repeatability** — tape mark on the string, ~50 up/down cycles,
   the mark returns to the same place.
5. **Heat** — motor and driver warm, not hot, after back-to-back
   full-length runs.

### Stage 2: the chain itself

The bench says nothing about bead engagement. That needs one test
print of the drive wheel (~3 g, ~30¢, not mounted to anything) with
the caliper-measured bead size, run on the real chain. A ready-made
ball-chain sprocket would be 6.0 mm pitch, and a pitch mismatch is
exactly what makes beads climb out of their pockets.

## Open questions and risks

- **Bead diameter** — 4.0 vs ~4.3 vs 4.5 mm. Calipers.
- **Connector through the clutch** — does it pass cleanly by hand?
- **StallGuard through a 5:1 gearbox** — expected to work, unproven
  until the bench.
- **Gearbox noise** — the main threat to "quiet"; belt drive is the
  fallback.
- **Housing depth** — ~80–90 mm off the casing with a geared motor.
- **Window casing material** — solid wood, MDF or vinyl-wrapped;
  decides the screws. The chain only stays seated if the mount is
  stiff.
- **Piscataway library printer model and white PETG availability** —
  for the eventual print run.

## Printing constraints (for later)

- Printed at Piscataway Public Library, $0.10/g, self-operated in
  makerspace hours.
- **Every printed part is white.** White PETG if a window turns out
  to be sun-exposed (PLA softens around 60 °C on a hot sill).
- 40–50% infill, 3+ perimeters, no supports.

## Layout

| Path | Contents | State |
|---|---|---|
| `scad/params.scad` | Every dimension. Chain values updated to the measurements above | Current |
| `scad/drive_wheel.scad` | Bead-chain sprocket | Geometry reusable; bore is sized for a 5 mm 28BYJ-48 shaft and needs the gearbox's (likely 8 mm) |
| `scad/housing*.scad`, `back_plate.scad`, `cord_guide.scad`, `assembly.scad` | Enclosure, wall plate, chain keeper | **Superseded** — sized around the 28BYJ-48 |
| `esphome/auto-shade.yaml` | Device config | **Superseded** — no position, no UART; to be rewritten for the bench |
| `docs/build-plan.md`, `docs/TRANSFER.md` | Original build plan and handoff | **Superseded** — 28BYJ-48 era |
| `stl/` | Build output (`make`), gitignored | — |

`make check` renders every part and reports manifold status;
`openscad scad/drive_wheel.scad` opens the wheel for editing, with
**Design → Automatic Reload and Preview** on.
