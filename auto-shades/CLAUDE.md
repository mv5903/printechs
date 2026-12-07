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
- **Every printed part is white.** Not a preference to trade away
  — all four parts, all three sets, no contrast pieces. If PETG
  is needed for a sunny window, it must be white PETG.
- Filament availability is unconfirmed; assume PLA. White PLA is
  the most commonly stocked colour, so this is a low-risk ask,
  but confirm before travelling.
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
- `housing.scad` + `housing_body.scad` / `back_plate.scad` —
  written, both render manifold. One box: motor at the top with
  the wheel exposed outside it, ESP32 + TMC2209 + USB-C breakout
  below behind an acrylic window, single USB-C cord out of the
  base, one panel button on the front. Replaces what the build
  plan called motor_case and electronics_box.
- `assembly.scad` — view only, never printed. Housing, wheel,
  keeper, chain and mock components in place. Check collisions
  here before spending filament.
- `cord_guide.scad` — the chain keeper. Insurance, not a
  load-bearing requirement. What actually holds the chain in the
  pockets is wrap angle plus tension: the wheel sits at the
  bottom of a hanging loop with both runs rising to the headrail
  clutch, so the resultant of the two tensions presses the chain
  into the wheel, the same way a bicycle chainring works. This is
  also why the mounting slots are vertical — sliding the housing
  down stretches the loop over the wheel and is what creates that
  tension. The keeper covers the slack cases: startup jolt,
  direction reversal, a chain that has stretched with age.
- `esphome/auto-shade.yaml` — written, never flashed. One-button
  garage-door logic: pressing while moving stops, pressing again
  reverses. Also exposes a normal HA `cover`.

## The shaft budget

The single tightest constraint in the whole design, and the one
that kills features. The 28BYJ-48 shaft is 10mm. The housing's
front wall takes `hub_face_t` of it and the wheel takes `wheel_h`.
That is the entire budget, and it has already ruled out three
obvious ideas: recessing the wheel into the front face, the
set-screw hub boss (needs 10.8mm, has 7.6mm), and running the
4.5/6.0 chain without thinning `hub_face_t`. Thinning that face
trades shaft length for chain clearance one-for-one. Both ends
are guarded — `housing_body.scad` warns on either.

Check `make check` output before assuming a parameter change was
harmless.

## Open questions

1. **Bead diameter and pitch are placeholders** (3.0mm / 4.0mm) in
   `params.scad`. Nothing should be printed at scale until real
   measurements replace them. Measure 10 beads and divide.
2. Window casing material unknown — solid wood, MDF, or vinyl-
   wrapped. Determines screw type.
3. **Measured chain force, 2026-12-07:** raising the shade takes
   **2.74 kg** of pull to break static friction (cans added to a
   bag hung on the chain until it moved; it then kept moving on
   its own, so running force is lower). This rules out a direct-
   drive NEMA 17 (~2.5 kg at a 12mm wheel radius) and the old
   `n_pockets = 16` / 28BYJ-48 assumptions. Design for roughly
   2x: ~5.5 kg of pull available.

## Print settings to request

- 40–50% infill (the screw bosses are the stress concentration)
- 3+ perimeters
- No supports needed on any part as designed — keep it that way

## Working style

Matthew is a software engineer; no need to explain git, YAML, or
build tooling. Do explain mechanical reasoning — that's the part
being learned here. Prefer bullets over prose. Push back on ideas
that won't work rather than implementing them silently.
