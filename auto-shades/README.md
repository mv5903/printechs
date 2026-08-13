# blind-motor

Motorising existing bead-chain blinds with a 3D-printed sprocket,
a 28BYJ-48 stepper, and ESPHome. Exposed to Home Assistant as a
`cover`. No cloud, no subscription, no modification to the blinds.

Full write-up: [`docs/build-plan.md`](docs/build-plan.md)

## Quickstart

```bash
make check              # render all parts, verify manifold
make                    # export STLs to stl/
openscad scad/drive_wheel.scad
```

In OpenSCAD, enable **Design → Automatic Reload and Preview**, then
edit `scad/params.scad` in your editor — the preview refreshes on
save.

## Before printing anything

`bead_diameter` and `bead_pitch` in `scad/params.scad` are
**placeholders**. Measure the real chain first: lay 10 beads
against a ruler, measure end to end, divide by 10.

Then print one drive wheel alone — 1.9 g, about a quarter at
library rates — and check the fit before committing to full sets.

## What to buy

Three windows, one self-contained unit per window. Prices are
ballpark and multi-packs are noted where the pack costs about what
a single costs.

**Electronics**

| Item | Need | Buy | Est. |
|---|---|---|---|
| 28BYJ-48 stepper, 5V | 3 | 5-pack | $13 |
| TMC2209 stepper driver v1.2 | 3 | 5-pack | $18 |
| ESP32-C3 SuperMini | 3 | 3-pack | $15 |
| USB-C breakout board, 5V out | 3 | 5-pack | $8 |
| USB-C charger, 5V 2A per port | 3 ports | one 3-port 30W+ | $20 |
| USB-C cables | 3 | 3-pack | $9 |
| 12mm panel-mount momentary button | 3 | 10-pack | $9 |
| Dupont jumper wires, male-female | 1 kit | 120pc | $7 |

**Hardware**

| Item | Need | Buy | Est. |
|---|---|---|---|
| M3 self-tapping screws, 8–10mm | 24 | assortment kit | $10 |
| #8 wood screws, 1.25", countersunk | 6 | small box | $6 |
| 2mm clear acrylic | 3 × 38 × 36mm | one 6×6" sheet | $8 |
| EPDM foam tape, 1/8" | 1 roll | weatherstrip roll | $8 |
| Double-sided tape or clear silicone | trace | — | $5 |

**Printing** — about 30 g per window, so ~$9 for all three at the
library's $0.10/g. Breakdown at 45% infill: housing body 21.5 g,
back plate 5.2 g, cord guide 1.8 g, drive wheel 1.9 g.

**Running total: roughly $140**, about $47 per window, with spares
left over from every pack. That is above the $75–95 in the build
plan, and the difference is honest scope: the plan assumed one
ESP32 might drive all three blinds off one supply. This design is
one self-contained unit per window — its own ESP, its own button,
its own cord — which is what you asked for and costs three of
everything.

Trim it by dropping to one ESP32 driving two nearby windows, or by
skipping the button on units you will only ever control from Home
Assistant.

**Screw count per unit**, since the M3s are easy to under-buy:
2 motor, 2 chain keeper, 4 back plate = 8, so 24 across three.

**Not on this list:** a multimeter, for setting the TMC2209's
current limit by its Vref pad. Assumed you have one.

24 of the M3s and all 6 wood screws are structural; the wood
screws want pre-drilling into the casing.

## Filament

**Every printed part is white.** All four parts, all three sets —
no accent colours, no contrast pieces. White PLA is also the
single most commonly stocked colour at a library makerspace, so
this is the lowest-risk request to make, but confirm it before
you go rather than after.

Two knock-ons:

- If a window turns out to be sun-exposed and PETG is the right
  call, ask specifically for **white** PETG. Colour availability
  in PETG is thinner than in PLA and this is the constraint most
  likely to go unmet.
- White reflects rather than absorbs, which slightly helps the
  one thermal worry here — PLA softens around 60°C and a sunny
  sill can reach it.

The acrylic window is the only part that is not white, and it is
bought, not printed.

## Layout

| Path | Contents |
|---|---|
| `scad/params.scad` | Every dimension. Edit here, not in geometry files. |
| `scad/drive_wheel.scad` | Bead-chain sprocket |
| `scad/housing.scad` | Enclosure modules, shared by the two printable wrappers |
| `scad/housing_body.scad` | Main box: motor, boards, window, button |
| `scad/back_plate.scad` | Wall plate with the tensioning slots |
| `scad/cord_guide.scad` | Chain keeper |
| `scad/assembly.scad` | Everything together. View only, never printed. |
| `stl/` | Build output. Regenerated, not hand-edited. |
| `esphome/` | Device config |
| `docs/` | Build plan |

## Status

Everything below renders manifold. Nothing has been printed, and
no dimension has been checked against a physical part.

- [x] Drive wheel
- [x] Housing body and back plate
- [x] Cord guide — chain keeper. Insurance against slack and
      direction reversal; tension does the real retaining.
- [x] ESPHome config, one-button garage-door logic
- [ ] Measure actual chain, replace placeholder dimensions
- [ ] Check every value in the COMPONENTS block of `params.scad`
      against the parts as delivered
- [ ] 2mm clear acrylic offcut for the window
- [ ] Confirm Piscataway printer model and filament options
