# Motorized Chain Blinds — Build Plan

Automating existing bead-chain blinds with a 3D-printed drive wheel, a stepper motor, and ESPHome, controlled from Home Assistant. No cloud, no subscription, no modification to the blinds themselves.

**Scope:** 3 windows. **Estimated total:** ~$75–95 including printing.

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
| Microcontroller | 1–3 | ESP32-C3 SuperMini or Wemos D1 Mini (3-pack) | $15 / 3-pack | One ESP32 can drive all 3 motors if the windows are close together; otherwise one per window |
| Power supply | 1–3 | 12V 2A DC adapter with barrel jack | $9 each | 12V gives the TMC2209 more headroom than 5V |
| Buck converter | 1–3 | LM2596 or MP1584 step-down module (5-pack) | $10 / 5-pack | Drops 12V → 5V to power the ESP32 |
| DC barrel jack adapter | 1–3 | Screw-terminal barrel jack (10-pack) | $7 / 10-pack | Saves cutting up the adapter's plug |

### Wiring and hardware

| Item | Qty | What to buy | Est. price | Notes |
|---|---|---|---|---|
| Dupont jumper wires | 1 kit | Male-female assorted, 120pc | $7 | Usually included free with the stepper multi-pack |
| Screw assortment | 1 kit | M3 + M4 metric kit | $12 | For mounting the printed case |
| Drywall anchors | 1 pack | Self-drilling plastic anchors | $6 | Depends on your wall; skip if mounting into the window frame |
| EPDM foam tape | 1 roll | 1/8" thick weatherstrip tape | $8 | Vibration isolation between case and wall — see noise section |
| Perfboard or terminal blocks | optional | Small prototyping board | $8 | Cleaner than bare Dupont connections if you want it permanent |
| Heat shrink tubing | optional | Assorted kit | $8 | Only if you solder rather than use Dupont |

### 3D printing

| Item | Qty | Source | Est. price | Notes |
|---|---|---|---|---|
| Drive wheel + motor case + cord guide | 3 sets | Piscataway Public Library (MiY makerspace), $0.10/gram | ~$12 total | ~40g per set at 40–50% infill |
| Electronics box | 3 | Same, or off-the-shelf ABS box | ~$3 total printed | Houses ESP32 + driver + buck converter |

**Filament choice:** PLA is fine. If any window gets strong direct afternoon sun, PETG is worth asking for instead — PLA softens around 60°C and a south-facing window sill can get there in summer.

### Optional upgrades

| Item | Qty | What to buy | Est. price | Notes |
|---|---|---|---|---|
| Reed switch / endstop | 3 | Magnetic reed switch, normally open | $9 / pack | Gives a hard "fully open" reference so position never drifts |
| Small project enclosure | 1–3 | ABS project box | $10 / pack | Tidies up the ESP32 + driver if it's visible |

**Running total:** roughly $75–95 for all three windows, with spare parts left over from every multi-pack.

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
| VM | 12V from power supply (+) |
| GND (power) | Power supply (−) |
| VIO | ESP32 3.3V |
| GND (logic) | ESP32 GND |
| EN | ESP32 GPIO (any free pin) — pull LOW to enable |
| STEP | ESP32 GPIO |
| DIR | ESP32 GPIO |
| MS1 / MS2 | Tie to GND or VIO to set microstepping (see below) |
| 1A / 1B | Motor coil A (blue / pink) |
| 2A / 2B | Motor coil B (yellow / orange) |

### Power

- 12V adapter → screw-terminal barrel jack → splits two ways:
  - Direct to TMC2209 **VM**
  - To buck converter input; buck output set to **5V**, feeding the ESP32's 5V pin
- Set the buck converter's output voltage with its trim pot **before** connecting the ESP32. Measure with a multimeter. Sending 12V into a 5V pin kills the board instantly.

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
2. **Motor case** — encloses the motor body, carries the mounting slots
3. **Cord guide** — retaining piece holding the chain against the wheel
4. **Electronics box** — a plain rectangular enclosure for the ESP32, TMC2209, and buck converter

Without the fourth, you end up with a clean motor housing and a bare circuit board hanging beside it.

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
| Core electronics | $55–70 |
| Wiring and hardware | $15–25 |
| 3D printing (3 sets) | ~$12 |
| **Total** | **~$75–95** |

Compared to commercial smart blind motors at $60–100 *per window* — most of them cloud-dependent — this comes in under the price of a single one, works entirely on your local network, and leaves you with spare parts for the next project.
