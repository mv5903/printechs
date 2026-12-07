# Auto-Shades — Transfer of Information

Everything needed to pick up the motorised-blinds project on another
machine. Written 2026-12-07 from the Mac (`~/git/printechs/auto-shades`).

---

## 1. One-paragraph summary

Motorise the three existing bead-chain blinds in the NJ rental.
A 3D-printed sprocket (drive wheel) grips each blind's existing chain
loop and is turned by a **28BYJ-48** stepper, driven by a **TMC2209**,
commanded by an **ESP32-C3 SuperMini** running **ESPHome**, exposed to
Home Assistant as a `cover`. One self-contained white printed box per
window: motor at the top with the wheel outside it, electronics behind
an acrylic window, one panel button, one USB-C cord. Nothing on the
blinds is cut or modified, so it is fully reversible for the rental.

---

## 2. Where everything lives

| What | Location | Travels with `git clone`? |
|---|---|---|
| Repo | `github.com/mv5903/printechs`, project in `auto-shades/` | — |
| Claude context and rules | `auto-shades/CLAUDE.md` | Yes |
| Shopping list and status | `auto-shades/README.md` | Yes |
| Full build plan | `auto-shades/docs/build-plan.md` | Yes |
| OpenSCAD sources | `auto-shades/scad/*.scad` | Yes |
| ESPHome config | `auto-shades/esphome/auto-shade.yaml` | Yes |
| Shenzhen sourcing notes | `printechs/docs/shenzhen-sourcing.md` | Yes |
| STL exports | `auto-shades/stl/*.stl` | **No.** `*.stl` is gitignored; regenerate with `make` |
| ESPHome secrets | `auto-shades/esphome/secrets.yaml` | **No.** Gitignored, and never created yet |
| Claude Code project memories | `~/.claude/projects/-Users-matt-git-printechs/memory/` | **No.** Their contents are in §9 |
| Obsidian note "Automatic Blinds" | Vault root, `Automatic Blinds.md` | Syncs through LiveSync. Early parts table only, superseded |
| `~/Downloads/motorized-chain-blinds-build-plan.md` | Mac only | No. **Stale v1** (12V + buck design). Ignore it |

---

## 3. Moving it to the PC

The repo is **private** on GitHub. Everything on the Mac, including the
Shenzhen notes and this file, was pushed on 2026-12-07, so GitHub is the
source of truth. The PC needs `gh auth login` (or a credential that can
read private repos) before cloning.

On the PC:

```bash
git clone https://github.com/mv5903/printechs.git
cd printechs/auto-shades
make check     # renders every part, reports manifold status
make           # writes stl/*.stl
```

Tooling the PC needs:

- **OpenSCAD 2026.06 or newer.** The Mac has `2026.06.12` from Homebrew.
  On Windows that means the **development snapshot**, not the 2021.01
  stable release. Older builds print `Simple: yes` instead of
  `(manifold)`. The Makefile matches both wordings, but the geometry
  has only been verified on 2026.06.
- **`make`** — use Git Bash with `make` installed (`choco install make`),
  or WSL. `make check` writes temp files to `/tmp`, which works in both.
  Without `make`, run `openscad -o stl/<part>.stl scad/<part>.scad` for
  each of `drive_wheel`, `housing_body`, `back_plate`, `cord_guide`.
- **ESPHome** (`pip install esphome`, or the HA ESPHome add-on) for
  flashing. The first flash is over USB; after that it updates over Wi-Fi.
- Optional: **OrcaSlicer**, for weight and time estimates once the
  library's printer model is known.

---

## 4. Status as of the last commit (2026-08-21)

**Done.** All of it is design work; everything renders manifold.

- [x] Parametric drive wheel (`drive_wheel.scad`)
- [x] Housing body + back plate (`housing_body.scad`, `back_plate.scad`, shared modules in `housing.scad`)
- [x] Cord guide / chain keeper (`cord_guide.scad`)
- [x] Assembly view for collision checks (`assembly.scad`, view only, never printed)
- [x] ESPHome config with one-button "garage-door" logic
- [x] Shopping list (~$140 for 3 windows), print weights, Shenzhen buying guide

**Not done.** Nothing physical has happened yet, as far as the repo shows.

- [ ] **Measure the real chain.** `bead_diameter = 3.0` and `bead_pitch = 4.0` in `params.scad` are placeholders. Lay 10 beads against a ruler and divide by 10.
- [ ] Check the casing material (solid wood, MDF or vinyl-wrapped). It decides the screw type.
- [ ] Caliper every value in the COMPONENTS block of `params.scad` against the parts as delivered.
- [ ] Confirm the Piscataway library's printer model, and that it stocks white PLA (and white PETG if a window gets sun).
- [ ] Print **one drive wheel** (~1.9 g, about a quarter) and test it on the chain.
- [ ] Do the unipolar→bipolar motor mod, breadboard one unit, set the current limit.
- [ ] Create `secrets.yaml`, flash, calibrate the open/closed step counts.
- [ ] Mount unit 1 and live with it for a few days before building units 2 and 3.

**Unknown — fill in.** The repo has no commits after August, so these
can't be checked from here:

- Did the move-in happen (planned mid-September 2026)?
- Did the October Shenzhen trip happen? Which parts were bought?
- Has the chain been measured?
- Home Assistant: no blind or shade entities were found. The HA API
  returned a 500 when this doc was written, so this isn't confirmed.
  Nothing has been flashed, so none are expected.

---

## 5. Design decisions that are settled (don't relitigate)

These are explained in full in `CLAUDE.md` and in the `params.scad`
comments. In short:

- **5V throughout, no 12V supply and no buck converter.** The 28BYJ-48 is a
  5V motor and the TMC2209 runs down to 4.75V. Power comes from a USB-C
  charger to a **separate USB-C breakout** in the housing base, which
  feeds the ESP32 5V pin and the TMC2209. It is separate because motor
  current shouldn't run through the SuperMini's own USB traces.
- **One self-contained unit per window.** This is why the cost is ~$140,
  not the v1 plan's $75–95.
- **Every printed part is white.** All four parts, all three sets. If a
  window needs PETG, it has to be white PETG.
- **Printing happens at Piscataway Public Library (MiY makerspace),
  $0.10/g.** Chosen over Jersey City because you can run the printers
  yourself and iterate in one session. You're a non-resident, so you
  get no priority queue.
- **Print settings:** 40–50% infill, 3+ perimeters, no supports on any part.
- **All dimensions live in `params.scad`.** Geometry files never hardcode a number.
- **Wheel core radius = `pitch_r` exactly.** A larger core makes each pocket
  mouth narrower than a bead.
- **Press-fit wheel, no set screw.** The shaft budget is 10 mm: the front wall
  takes 2.4 mm and the wheel 6.8 mm. A set-screw hub needs 10.8 mm and
  only 7.6 mm is free. A screw through the wheel body always breaks into a
  pocket, because the clearance reduces to `bead_pitch/2`.
- **No recessing the wheel into the face.** There's no shaft left to do it with.
- **If the chain is 4.5/6.0:** set `hub_face_t = 1.7`. That is verified.
  Don't go to 1.2.
- **Chain retention comes from wrap angle plus tension.** The keeper is only
  insurance. The back plate's **vertical slots** let you slide the
  housing down to tension the loop.
- **Mount into the wooden window casing with #8 × 1.25" countersunk screws,
  pre-drilled.** Not into drywall, and never with adhesive strips.
- **The front face is structural** (the motor mounts to it). You service the
  unit from the back: the back plate stays on the casing and the body
  lifts off.
- **`n_pockets = 16`** gives a ~10 mm pitch radius, about 3 kg of pull at
  ~0.3 Nm. Revisit it if a blind is stiff.

---

## 6. Wiring (current design)

ESP32-C3 SuperMini → TMC2209, as assumed by `esphome/auto-shade.yaml`:

| Signal | ESP32 pin |
|---|---|
| STEP | GPIO4 |
| DIR | GPIO5 |
| EN (active LOW; the yaml sets `inverted: true`) | GPIO6 |
| Panel button, to GND (internal pull-up) | GPIO7 |

- After the mod, the motor coils are blue/pink = A (1A/1B) and
  yellow/orange = B (2A/2B).
- **Motor mod:** pop the blue cover, cut the PCB trace to the red
  centre-tap wire, snip the red wire off. If you skip the mod, use the
  bundled ULN2003 instead (louder).
- **Before the first run, turn the current trimpot fully CCW,** then raise it
  until the blind moves reliably. The motor wants ~200–250 mA per coil.
- **Never unplug the motor while the driver is powered.** That kills the TMC2209.
- Budget ~0.7 A per unit, so a 2 A USB port is plenty.

---

## 7. Known gaps found while writing this (unverified, check before flashing)

Nobody has tested any of these on hardware yet. Each is worth a look:

1. **The speed is probably far too slow.** The 28BYJ-48 is ~2048 full
   steps per output revolution, so at 1/16 microstepping one revolution is
   ~32,768 steps. At the configured `max_speed: 250 steps/s` that is
   **~2 minutes per wheel revolution**. One revolution moves ~64 mm of
   chain (16 pockets × 4 mm). A full blind travel of 1–2 m would take
   tens of minutes. Either raise `max_speed` a lot (the motor tops out
   around 10–15 RPM, i.e. several thousand microsteps/s) or use a coarser
   microstep. A full open or close will take minutes even at best.
2. **`sleep_when_done` is missing from the yaml**, though the build plan
   calls for it. Without it, the driver stays enabled and hums at holding
   current all the time.
3. **Position is lost on reboot.** The stepper starts at 0, which the
   config treats as "open". After a power cut, a closed blind will think
   it's open. Possible fixes: a reed-switch endstop and re-homing (already
   an optional upgrade), or `restore_value` on a position global.
4. **The cover reports only open or closed, with no position.** The yaml
   sets no `position` or `has_position`, so HA gets no slider. That's fine
   for v1 if it's intentional.
5. **TMC2209 MS1/MS2:** in standalone mode, both LOW = 1/8 and both HIGH
   (to VIO) = **1/16**. The build plan only says "GND or VIO".
6. **VIO at 5V with 3.3V ESP32 logic.** The current plan ties VIO to 5V, while
   the v1 plan tied it to the ESP32's 3.3V. Check the TMC2209's input-high
   threshold. Tying VIO to 3.3V is the safer choice.
7. **USB 5V sag.** The TMC2209 cuts out below ~4.75 V. A long or thin USB
   cable under motor load could get close to that.

---

## 8. Secrets the ESPHome config expects

Create `auto-shades/esphome/secrets.yaml`. It's gitignored, so never commit it:

```yaml
wifi_ssid: "..."
wifi_password: "..."
api_key: "..."        # 32-byte base64; `esphome` can generate one
ota_password: "..."
```

There's one yaml per window. Copy it and change `name`, `friendly`,
`open_steps` and `closed_steps`. Once flashed, HA should auto-discover
each device through the ESPHome integration.

---

## 9. Context that only existed on the Mac (Claude Code memories)

These came from `~/.claude/projects/-Users-matt-git-printechs/memory/`.
Claude Code on the PC won't have them unless you paste them in or
recreate them:

- **Apartment move-in, mid-September 2026.** Every `printechs` project is
  a build for this new northern-NJ rental. Anything that needs a
  measurement of the apartment was blocked until then. (The same apartment
  has a south-east-facing balcony with an outdoor GFCI outlet; that's
  `auto-garden/`.)
- **Every printechs build must be reversible, because it's a rental.** Reject
  anything that needs permanent modification, large holes or landlord
  permission. Prefer tension, clamping and existing fixtures.
- **Working style** (also in `CLAUDE.md`): Matthew is a software engineer,
  so there's no need to explain git, YAML or build tooling. Do explain the
  mechanical reasoning. Prefer bullets over prose. Push back on ideas
  that won't work.

---

## 10. Sibling content in the same repo

- `printechs/auto-garden/` is a separate project (balcony irrigation, ESPHome,
  HA package). It travels in the same clone.
- `printechs/docs/shenzhen-sourcing.md` has the October 2026 Huaqiangbei
  buying guide. The auto-shades list came to roughly ¥400 / ~$55 for 5–6
  sets of motors, drivers, ESP32s, breakouts, buttons, JST kit, screws and
  reed switches. It also recommends buying digital calipers in NJ before
  move-in.
