# Motorized Chain Blinds — Build Plan

Automating existing bead-chain blinds with a 3D-printed drive wheel, a stepper motor, and ESPHome, controlled from Home Assistant. No cloud, no subscription, no modification to the blinds themselves.

**Scope:** 3 windows, one self-contained unit each. **Estimated total:** ~$140 including printing.

---

## How it works

The blind's existing bead chain loop wraps around a 3D-printed sprocket wheel with pockets sized to seat individual beads. The wheel press-fits onto a stepper motor's D-shaped shaft. When the motor turns, the chain is pulled exactly as if you were pulling it by hand — the blind's own internal headrail mechanism does the real mechanical work.

The motor is driven by a TMC2209 stepper driver, commanded by an ESP32 running ESPHome firmware. ESPHome exposes it to Home Assistant as a standard `cover` entity, so it gets open/close/position controls, automations, and voice control for free.

Nothing about the blind is cut, drilled, or permanently altered — the chain is simply routed over the wheel. Fully reversible, which matters in a rental.

---

## Parts list

Prices are ballpark as of mid-2026 and will drift. Multi-packs are noted because for most of these items the 5-pack costs about the same as buying one.

### Core electronics

| Item | Qty needed | What to buy | Est. price | Notes |
|---|---|---|---|---|
| Stepper motor | 3 | 28BYJ-48 5V (5-pack, e.g. ELEGOO/GeeekPi) | $13 / 5-pack | Comes bundled with ULN2003 boards you won't use if going TMC2209 — keep as backup |
| Stepper driver | 3 | TMC2209 v1.2 (5-pack) | $18 / 5-pack | The quiet option. Requires the motor mod below |
| Microcontroller | 3 | ESP32-C3 SuperMini (3-pack) | $15 / 3-pack | One per window. One ESP32 could drive all three if the windows are adjacent, but the housing is a self-contained unit |
| Power supply | 3 ports | 5V 2A per port USB-C charger | $20 / 3-port | See the power note below — this design is 5V throughout |
| USB-C breakout | 3 | 5V breakout board (5-pack) | $8 / 5-pack | Panel-mounts in the housing base. Keeps motor current out of the ESP32's USB traces |
| Push button | 3 | 12mm panel-mount momentary (10-pack) | $9 / 10-pack | One button per unit, garage-door behaviour |

### Wiring and hardware

| Item | Qty | What to buy | Est. price | Notes |
|---|---|---|---|---|
| Dupont jumper wires | 1 kit | Male-female assorted, 120pc | $7 | Usually included free with the stepper multi-pack |
| M3 self-tapping screws | 24 | 8–10mm, assortment kit | $10 | 8 per unit: 2 motor, 2 chain keeper, 4 back plate |
| #8 wood screws | 6 | 1.25", countersunk | $6 | Two per unit into the window casing. Pre-drill |
| Clear acrylic | 3 pieces | 2mm, 6×6" sheet | $8 | Score and snap to 38 × 36mm |
| Drywall anchors | 1 pack | Self-drilling plastic anchors | $6 | Depends on your wall; skip if mounting into the window frame |
| EPDM foam tape | 1 roll | 1/8" thick weatherstrip tape | $8 | Vibration isolation between case and wall — see noise section |
| Perfboard or terminal blocks | optional | Small prototyping board | $8 | Cleaner than bare Dupont connections if you want it permanent |
| Heat shrink tubing | optional | Assorted kit | $8 | Only if you solder rather than use Dupont |

### 3D printing

| Item | Qty | Source | Est. price | Notes |
|---|---|---|---|---|
| Housing body, back plate, cord guide, drive wheel | 3 sets | Piscataway Public Library (MiY makerspace), $0.10/gram | ~$9 total | 30g per set at 45% infill, measured from the exported STLs. **White filament — every part.** |
| 2mm clear acrylic window | 3 | One 6×6" sheet, score and snap | ~$8 | The only part that is not printed and not white |

**Filament choice:** PLA is fine, and **every printed part is white** — all four parts, all three sets, no contrast pieces. White PLA is the most commonly stocked colour at a makerspace, so this is a low-risk ask, but confirm it before travelling rather than after. If any window gets strong direct afternoon sun, ask for **white PETG** instead — PLA softens around 60°C and a south-facing sill can reach it. Colour choice is thinner in PETG than PLA, so that is the request most likely to go unmet.

### Optional upgrades

| Item | Qty | What to buy | Est. price | Notes |
|---|---|---|---|---|
| Reed switch / endstop | 3 | Magnetic reed switch, normally open | $9 / pack | Gives a hard "fully open" reference so position never drifts |
| 2-pin JST pigtails | 3 | JST-XH assortment | $8 / kit | So the front-panel button unplugs instead of being desoldered when the body comes off |

**Running total:** roughly $140 for all three windows, about $47 each, with spares left over from every multi-pack.

That is above this plan's original $75–95, and the difference is scope rather than drift: the early estimate assumed one ESP32 and one supply might serve all three blinds. Each window now gets a self-contained unit with its own controller, button and cord. Trim it back by sharing one ESP32 between two adjacent windows, or by omitting the button on any unit that will only ever be driven from Home Assistant.

---

## The TMC2209 motor modification

This is the one genuinely fiddly step, and it's worth understanding before you order.

The 28BYJ-48 ships as a **unipolar** motor (5 wires). The TMC2209 drives **bipolar** motors (4 wires). Converting between them is a known, well-documented mod:

1. Pop the blue plastic cover off the motor — it's held by two small tabs.
2. Inside you'll see a small PCB where the five wires terminate. The **red** wire is the common center tap.
3. Cut the PCB trace connecting the red wire to the rest of the circuit. A hobby knife scored across the trace is enough.
4. Snip the red wire off entirely — you now have a 4-wire bipolar motor.
5. Reassemble.

After the mod, the wire pairs are: blue/pink = coil A, yellow/orange = coil B.

**If this sounds like more than you want to do:** skip the TMC2209 entirely and use the ULN2003 boards that came bundled with the motors. It's plug-and-play with zero modification. The tradeoff is audible coil whine during movement instead of near-silence. For a blind that runs twice a day, plenty of people find that perfectly acceptable. You can always upgrade later — the ESPHome config change is three lines.

---

## Wiring

### TMC2209 to ESP32

| TMC2209 pin | Connects to |
|---|---|
| VM | 5V from the USB-C breakout (+) |
| GND (power) | Power supply (−) |
| VIO | 5V from the USB-C breakout (+) |
| GND (logic) | ESP32 GND |
| EN | ESP32 GPIO (any free pin) — pull LOW to enable |
| STEP | ESP32 GPIO |
| DIR | ESP32 GPIO |
| MS1 / MS2 | Tie to GND or VIO to set microstepping (see below) |
| 1A / 1B | Motor coil A (blue / pink) |
| 2A / 2B | Motor coil B (yellow / orange) |

### Power

**This design is 5V end to end.** Earlier drafts of this plan used a 12V supply with a buck converter down to 5V for the ESP32. That was dropped: the 28BYJ-48 is natively a 5V motor and the TMC2209 runs down to about 4.75V, so at the speeds a blind moves the 12V headroom bought nothing and cost a buck converter and a barrel jack inside every housing. It also means one USB-C cord per unit and no adapter to set up with a multimeter.

- USB-C charger → USB-C breakout board panel-mounted in the housing base
- Breakout 5V and GND split two ways: to the ESP32's 5V pin, and to the TMC2209's **VM** and **VIO**
- Budget about 0.7A per unit: two coils at ~250mA plus the ESP32. A 2A port is ample.

The breakout is deliberately a separate board rather than powering everything through the ESP32's own USB socket — half an amp of motor current is more than a SuperMini's USB traces and protection diode are meant to pass.

If a blind turns out stiff enough to stall at 5V, going back to 12V is a supply swap plus a buck converter; nothing in the printed parts changes.

### Two critical warnings

1. **Never disconnect the motor while the driver is powered.** Back-EMF from an open coil will destroy a TMC2209. Power down first, every time.
2. **Set the current limit before first run.** The TMC2209 has a tiny trim potentiometer that sets coil current. The 28BYJ-48 wants roughly 200–250mA per coil. Turn the pot fully counter-clockwise (minimum) to start, then increase gradually until the motor moves the blind reliably. Too high and you'll cook the motor.

### Microstepping

MS1/MS2 jumpers set the step subdivision. **1/16 microstepping** is the sweet spot here — dramatically quieter than full steps, with plenty of torque left for a chain that needs under 1kg of pull. Higher subdivisions cost torque for smoothness you won't perceive.

---

## Keeping it quiet

Noise comes from two places: the motor's own coil whine, and vibration transmitted into the building structure. The second is usually louder.

- **Microstep at 1/16.** Single biggest factor. Moves the whine above the frequency your ear finds grating.
- **Run it slow.** Set `max_speed` low in ESPHome. A blind has no reason to move fast, and slower stepping is quieter stepping.
- **Isolate the mount.** Put EPDM foam tape between the printed case and the wall or frame. A rigidly bolted motor turns the window frame into a speaker cone. This is the highest-value five minutes in the whole build.
- **Print the case at 40–50% infill.** More mass damps vibration. Costs about $1 extra per set at library rates.
- **Enable `sleep_when_done`.** Cuts holding current when idle, eliminating the standby hum. The blind holds position mechanically anyway.
- **Add a smooth acceleration ramp** in the ESPHome config. Sudden starts and stops are what you actually hear from another room.

---

## Software

ESPHome is YAML configuration, not code you compile yourself. You write a config file, flash it over USB once, and every subsequent update goes over WiFi.

Rough shape of the config:

```yaml
esphome:
  name: bedroom-blind

esp32:
  board: esp32-c3-devkitm-1

wifi:
  ssid: !secret wifi_ssid
  password: !secret wifi_password

api:
  encryption:
    key: !secret api_key

stepper:
  - platform: a4988          # A4988 platform also drives TMC2209 in step/dir mode
    id: blind_motor
    step_pin: GPIO4
    dir_pin: GPIO5
    sleep_pin: GPIO6
    max_speed: 250 steps/s
    acceleration: 200 steps/s^2
    deceleration: 200 steps/s^2

cover:
  - platform: template
    name: "Bedroom Blind"
    device_class: shade
    # open/close/stop actions driving the stepper to calibrated positions
```

The step counts for fully-open and fully-closed are found empirically: jog the motor in increments, note where the blind bottoms out and tops out, hard-code those numbers.

Once flashed, Home Assistant auto-discovers the device. No manual integration setup.

---

## Housing and mounting

Everything visible is printed, so the finished result looks deliberate rather than improvised. Four printed pieces per window:

1. **Drive wheel** — the sprocket that sits on the motor shaft
2. **Housing body** — one box holding the motor at the top and the ESP32, TMC2209 and USB-C breakout below, with an acrylic window and the button on the front face. Replaces what earlier drafts split into a motor case and a separate electronics box.
3. **Back plate** — carries the vertical tensioning slots and the foam pocket, and stays screwed to the casing when the body lifts off
4. **Cord guide** — chain keeper over the bottom arc of the wheel

The front face is structural rather than a removable lid, because the motor mounts to it. Servicing happens from the back.

### Where to screw it

**Mount into the window casing — the wood trim around the window — not the drywall.**

The load is light; chain pull is under a kilogram. The issue is *stiffness*, not strength. A drywall anchor allows a millimetre or two of flex under load, and that flex is precisely what makes the chain skip out of the bead pockets. Solid wood removes it entirely. Bonus: smaller holes, which matters at move-out.

Use #8 wood screws, roughly 1.25" long, countersunk. Pre-drill.

**Verify the casing first.** Press a thumbtack into an inconspicuous spot. Some newer buildings use MDF or hollow vinyl-wrapped trim rather than solid wood. MDF holds screws poorly — if that's what you have, pre-drill and switch to coarse-thread screws.

**Fallbacks, in order of preference:**

| Method | Holds well? | Hole size | When to use |
|---|---|---|---|
| Screws into wood casing | Excellent | Small | Default choice |
| Toggle bolts into drywall | Good | ~1/2" | No usable casing |
| Tension-fit bracket in recess | Marginal | None | Deep recess, no drilling allowed |
| Adhesive strips | No | None | Don't — sustained sideways load is their worst case |

### Design details to build into the housing

- **Vertical slots, not round holes**, for the mounting screws. This is what lets you slide the assembly up or down to tension the chain before tightening. You will not get the placement right on the first try, so this is non-negotiable.
- **A recessed pocket for the foam isolation tape**, so it sits flush and the housing doesn't rock.
- **Countersunk screw holes** so heads sit flush.
- **40–50% infill, 3+ perimeters.** The screw bosses are the stress concentration; thin walls crack there over months. Costs a few grams.

---

## The 3D printed parts

The drive wheel is the only part that must match your specific chain. Before printing, measure:

- **Bead diameter** — the width of one bead
- **Bead pitch** — center-to-center spacing between adjacent beads

Best method without calipers: measure across 10 beads with a ruler and divide by 10. That cancels most of your reading error.

Common sizes are 3mm beads at 4mm pitch, and 4.5mm beads at 6mm pitch, but they vary by manufacturer — do not assume.

Rather than hunting for a model that happens to match, the parts are modelled parametrically in OpenSCAD in this repo. Bead diameter and pitch are variables in `scad/params.scad`; adapting to a different chain is a two-number change.

```
make          # export all STLs to stl/
make check    # render everything, confirm meshes are manifold
```

`make check` prints derived dimensions and a manifold verdict for each part. `(manifold)` with `Status: NoError` means it will slice. Anything else will not. (Older OpenSCAD builds print "Simple: yes" for the same thing.)

### Where it gets printed

**Piscataway Public Library, MiY makerspace** — $0.10 per gram, STL or OBJ.

Chosen over the closer Jersey City library specifically because Piscataway allows patrons to operate the printers themselves during open hours or by appointment. For a part whose fit must be tuned against a physical chain, same-session iteration is worth more than proximity. Jersey City's service is submit-and-wait, capped at one file per week with a four-hour print ceiling — workable for final parts, useless for prototyping.

Practical notes:

- Non-residents are served first-come, first-served but without priority queue status
- Staff quote print time and cost for approval before running the job
- Only completed prints are charged — misprints cost nothing
- Confirm their printer model to pick the right OrcaSlicer profile for estimates
- State 40–50% infill explicitly; don't rely on their default
- Ask whether PETG is available if any window gets strong direct sun

### Prototype before committing

The drive wheel alone is around 2–3 grams — call it a quarter. Print one, test it against the actual chain, and only commit to full sets once the pocket clearance is confirmed. `pocket_clearance` in `params.scad` is the first number to tune: too tight and the chain binds, too loose and it skips beads.

---

## Build order

1. Measure the chain (bead diameter and pitch)
2. Check the window casing — solid wood, MDF, or vinyl? Measure its width
3. Source or model the STL files; get them printed at the library
4. Do the unipolar-to-bipolar motor mod on all three motors
5. Breadboard one complete unit on the bench — motor, driver, ESP32, power
6. Set the TMC2209 current limit with the motor free-spinning
7. Flash ESPHome, confirm the device appears in Home Assistant
8. Test the drive wheel against a chain by hand before mounting anything
9. Mount unit one into the casing, calibrate open/close step counts, live with it for a few days
10. Build the remaining two once you know the first one works

Resist the urge to build all three at once. Whatever goes wrong will go wrong three times.

---

## Realistic failure modes

- **Chain skips out of the pockets.** Almost always tension. Slide the case down in its mounting slots until the slack is gone.
- **Position drifts over weeks.** Steppers are open-loop; missed steps accumulate. Fix with a reed switch endstop and a nightly re-homing automation.
- **Motor stalls on a stiff blind.** Increase the current limit slightly, or print a larger-diameter drive wheel (more torque, slower travel). If it still stalls, the blind's own mechanism probably needs lubricating.
- **Whining that microstepping didn't fix.** It's the mount, not the motor. Add foam.

---

## Cost summary

| Category | Estimated cost |
|---|---|
| Core electronics | ~$92 |
| Wiring and hardware | ~$39 |
| 3D printing (3 sets, ~90g white PLA) | ~$9 |
| **Total** | **~$140**, about $47 per window |

Compared to commercial smart blind motors at $60–100 *per window* — most of them cloud-dependent — three of these come in around the price of two, work entirely on your local network, and leave you with spares from every multi-pack.
