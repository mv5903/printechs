# CLAUDE.md

Context for Claude Code working in this repo.

## What this is

Motorising three existing bead-chain blinds in a rented apartment.
A 3D-printed sprocket grips the blind's existing chain and is
turned by a 28BYJ-48 stepper, driven by a TMC2209, commanded by an
ESP32 running ESPHome, exposed to Home Assistant as a `cover`.

Nothing about the blinds is cut or permanently modified. Reversible
by design — it's a rental.

## Hard constraints

- **Printing is done at Piscataway Public Library**, $0.10/gram.
  STL or OBJ. Staff review and prep files. Self-operation is
  possible during makerspace open hours or by appointment, which
  is why this library was chosen over the closer Jersey City one —
  same-session iteration instead of a two-week mail loop.
- **Non-resident**, so no priority queue status.
- Filament availability is unconfirmed; assume PLA. Ask about PETG
  if a window turns out to be sun-exposed.
- Printer model at Piscataway is **unconfirmed** — needed to pick
  the right OrcaSlicer profile for weight/time estimates.

## Repo layout

This project lives in `auto-shades/` inside the `printechs` repo,
which is a container for print projects. Paths below are relative
to `auto-shades/`; run `make` from there.

```
scad/       OpenSCAD sources. params.scad holds every dimension.
stl/        Exported meshes. Regenerate with `make`; not hand-edited.
esphome/    Device YAML.
docs/       Build plan, shared with others.
```

## Rules for editing

- **All dimensions live in `scad/params.scad`.** Geometry files
  read from it and never hardcode a number. If you find yourself
  writing a literal dimension in a geometry file, it belongs in
  params instead.
- The wheel's core radius must equal `pitch_r` exactly. If the
  core were larger, each pocket's mouth would be narrower than a
  bead and the chain could not seat. Don't "improve" this.
- The set screw lives in a hub boss stacked above the chain
  channel, not in the wheel body. It is not a stylistic choice:
  the clear radial distance from a bead pocket to the best
  possible screw axis reduces to exactly `bead_pitch/2`,
  regardless of `n_pockets`, and that is 2.0mm against the
  3.25mm a 2.5mm screw needs. Any radial hole through the wheel
  body breaks into a pocket. Don't move it back.
- The set screw rides low in the boss rather than centred in it.
  The wheel consumes 6.8 of the shaft's 10mm, so there is very
  little shaft left to clamp. `make check` warns if the hole
  clears the end of the shaft.
- Every geometry file ends with `echo()` calls reporting derived
  dimensions. Keep them — they're the fastest way to catch a
  parameter change that silently broke something.
- Verify any geometry change renders manifold before committing:
  `make check`. `(manifold)` plus `Status: NoError` in the output
  means it will slice. (OpenSCAD <= 2021 phrased this as
  "Simple: yes"; the installed build here is 2026.06 and uses the
  newer wording.)

## Current status

- `drive_wheel.scad` — written, renders manifold in both the plain
  and set-screw configurations, untested against a real chain.
- `motor_case.scad` — not started. Needs vertical mounting slots
  (for chain tensioning), a recessed pocket for foam isolation
  tape, and countersunk screw holes.
- `cord_guide.scad` — not started, and it is the part that keeps
  the chain in the pockets. The wheel alone retains nothing: the
  flanges stop sideways walk-off and the pockets stop
  circumferential slip, but nothing resists the chain lifting
  radially off the wheel. Engagement depends entirely on wrap
  angle and tension, exactly like a bicycle chainring, and the
  slack side of a blind chain has almost no tension in it. The
  guide is the derailleur cage equivalent. Until it exists,
  "chain skips out of the pockets" is expected, not a bug.
- `electronics_box.scad` — not started.
- ESPHome config — not started.

## Open questions

1. **Bead diameter and pitch are placeholders** (3.0mm / 4.0mm) in
   `params.scad`. Nothing should be printed at scale until real
   measurements replace them. Measure 10 beads and divide.
2. Window casing material unknown — solid wood, MDF, or vinyl-
   wrapped. Determines screw type.
3. `n_pockets = 16` was chosen to put pitch radius near 10mm,
   which gives roughly 3kg of chain pull from the motor's ~0.3Nm.
   Revisit if the blind turns out stiff.

## Print settings to request

- 40–50% infill (the screw bosses are the stress concentration)
- 3+ perimeters
- No supports needed on any part as designed — keep it that way

## Working style

Matthew is a software engineer; no need to explain git, YAML, or
build tooling. Do explain mechanical reasoning — that's the part
being learned here. Prefer bullets over prose. Push back on ideas
that won't work rather than implementing them silently.
