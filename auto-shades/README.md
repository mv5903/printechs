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

Then print one drive wheel alone — roughly 2–3 grams, about a
quarter at library rates — and check the fit before committing to
full sets.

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
