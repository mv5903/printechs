# CLAUDE.md

Context for Claude Code working in this project.

## What this is

An automated drip-watering system for a **south-east facing
apartment balcony in NJ (zone 7b)**, plus the growing plan it
serves. One main water tank, a 12V pump, pressure-compensating
drip emitters into containers, and an ESP32 running ESPHome
exposed to Home Assistant.

Priority order, deliberately staged:

1. **Fresh culinary herbs** — parsley first, then the rest.
2. Fruits and vegetables, spring 2027 onward.
3. Indoor "sister" plants propagated from the balcony stock, to
   make the indoor space feel better in winter.

The watering hardware is built once and scales by adding zones.
The planting expands into it.

## Site facts (answered, do not re-ask)

- **Orientation:** south-east. Roughly 6–8 h direct sun in summer,
  5–6 h in autumn, effectively all of it before ~1–2 PM.
- **Power:** GFCI outlet on the balcony. Mains 12V supply, no
  battery or solar, no deep sleep, no power budgeting.
- **Move-in:** mid-September 2026. Fall planting is live; the
  first full season is 2027.
- **Rental.** Reversible by design, same as `auto-shades`.

## Hard constraints

- **Nothing may drip onto the balcony below.** Every container
  sits in a saucer or a common tray. Emitter runtimes are tuned
  to wet the rootball without producing runoff. This is the
  constraint that most shapes the schedule.
- **The tank must be sealed** — mosquitoes breed in open standing
  water in a NJ summer, and that is both a nuisance and the fast
  route to a complaint. Sealed lid, or Bti (Mosquito Bits) if any
  gap exists.
- **The tank and lines must be drained before the first hard
  freeze**, typically mid-to-late November. Water expands; a
  frozen pump or valve body cracks.
- **No fertiliser in the tank.** It grows biofilm and algae and
  clogs 2 L/h emitters, which are the least serviceable part of
  the system. Feed by hand.
- **Outdoor printed parts must not be PLA.** PLA softens around
  60 °C and a sunlit balcony surface reaches it. PETG or ASA, and
  light colours over dark. Filament availability at the library
  is the open question here, same as the other project.
- Printing is done at **Piscataway Public Library**, $0.10/gram,
  STL or OBJ, self-operation possible during makerspace hours.

## Repo layout

Lives in `auto-garden/` inside the `printechs` repo. Paths are
relative to `auto-garden/`.

```
docs/growing-plan.md   Plants, calendar, water demand per crop.
docs/build-plan.md     Hardware, plumbing, wiring, failure modes.
esphome/               Device YAML.
ha/                    Home Assistant package: schedule + alerts.
scad/                  Printed parts. Empty until the layout is measured.
stl/                   Build output. Regenerated, not hand-edited.
```

## Design rules

- **Zone by water demand, never by physical location.** Parsley,
  cilantro, mint and basil want consistently moist soil.
  Thyme, oregano, sage and rosemary want to dry out between
  waterings and rot if treated the same. Two pots side by side
  can belong to different zones.
- **Never trust one sensor to protect the pump.** The ultrasonic
  gives a continuous level reading; a separate low-level float
  switch is a hard interlock. A dry-running diaphragm pump dies
  in under a minute.
- **Every pump/valve activation has a maximum runtime enforced on
  the ESP32**, not in Home Assistant. If WiFi or HA drops mid-
  cycle the balcony must not flood.
- Soil moisture probes are **advisory, not the control loop**.
  Capacitive probes drift and corrode outdoors. The schedule
  waters; moisture readings tell you whether the schedule is
  right and can veto an unnecessary cycle.
- Probes are powered from a GPIO-switched MOSFET and read only
  during a sample. Continuously energised probes in wet soil
  corrode in weeks.

## Current status

- `docs/growing-plan.md` — written. Fall 2026 planting list,
  overwintering, spring 2027 expansion, indoor propagation.
- `docs/build-plan.md` — written. Nothing bought or built.
- `esphome/auto-garden.yaml` — written, never flashed.
- `ha/auto-garden.yaml` — written, never loaded.
- `scad/` — empty. Printed parts are deliberately deferred until
  the balcony is measured and the pots are chosen.

## Open questions

1. Balcony dimensions, railing profile, and any weight limit in
   the lease. Determines pot count and whether rail planters are
   allowed at all.
2. Is the balcony covered? If an overhang keeps rain off, the
   rain-skip automation is pointless and demand is higher than
   estimated.
3. Tank refill route. No hose bib is assumed; a 5 gal tank is
   ~42 lb and gets refilled by watering can.
4. Whether the lease or building rules restrict balcony planters.
5. Library filament: is PETG or ASA available, and in what
   colours? PLA is unusable for the outdoor parts.

## Working style

Matthew is a software engineer; no need to explain YAML, git, or
Home Assistant plumbing. Do explain horticultural and hydraulic
reasoning — that is the part being learned here. Prefer bullets
over prose. Push back on ideas that will not work rather than
implementing them silently.
