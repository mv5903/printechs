# auto-garden

An automated drip-watering system for a south-east balcony in NJ
(zone 7b), and the growing plan it serves. One sealed tank, a 12V
diaphragm pump, pressure-compensating emitters, an ESP32 running
ESPHome, exposed to Home Assistant. Local only.

Herbs first, vegetables next spring, indoor cuttings after that.

- Plants, calendar and water demand — [`docs/growing-plan.md`](docs/growing-plan.md)
- Hardware, plumbing, wiring, failure modes — [`docs/build-plan.md`](docs/build-plan.md)

## The site

| | |
|---|---|
| Zone | 7b, northern NJ |
| Orientation | South-east — ~6–8 h sun in summer, nearly all of it before 1 PM |
| Power | GFCI outlet on the balcony |
| Planting starts | Mid-September 2026 |
| First frost | ~November 5–20 |

South-east is a good balcony: you get the morning half of the day,
so leaves dry early and pots are not baking through the afternoon
peak. Full-sun crops work next spring, just a little later and a
little less heavily than they would facing south-west.

## Plant this September

Buy transplants: **parsley** (the priority, 8–10" deep pot for the
taproot), chives, thyme, oregano, sage, rosemary, mint. Direct sow:
cilantro, arugula, lettuce, spinach, radish — autumn is genuinely
their better season.

Skip basil outdoors; it stops below 50 °F and NJ nights hit that by
late September. Buy one anyway and start the indoor track with it.

## Do this before automating anything

**Water by hand for two weeks.** Your balcony's wind and your pots
determine the drying rate, and a schedule copied from a table and
never checked is how containers drown. Two weeks of hand watering
gives you the numbers the automation should use.

## What it costs

| | |
|---|---|
| Irrigation system (one-time) | ~$160 |
| Pots, soil, plants, feed | ~$130 |
| **Phase 1 total** | **~$290** |
| Each extra zone later | ~$12 + tubing |

## Design decisions worth knowing

- **Diaphragm pump, not submersible.** Pressure-compensating
  emitters only compensate above ~1 bar. A cheap submersible makes
  ~0.3 bar, so the far end of the run quietly dries out.
- **Zones are grouped by water demand, not by location.** Parsley,
  cilantro, mint and basil want steady moisture; thyme, oregano,
  sage and rosemary want to dry out and rot if watered the same.
- **Two independent level sensors.** Ultrasonic for a continuous
  reading, plus a float switch as a hard cutoff. A dry-running
  diaphragm pump dies in under a minute.
- **Max runtime is enforced on the ESP32, not in HA.** A failed
  interlock is a dead plant; a stuck pump is water running onto the
  neighbour's balcony for hours.
- **No fertiliser in the tank.** It grows biofilm and clogs the
  least serviceable part of the system. Feed by hand.
- **Sealed, opaque tank.** Light grows algae, open water breeds
  mosquitoes.

## Layout

| Path | Contents |
|---|---|
| `docs/growing-plan.md` | Plants, calendar, per-crop water demand |
| `docs/build-plan.md` | Parts, plumbing, wiring, build order, failure modes |
| `esphome/auto-garden.yaml` | Device config. Interlocks live here |
| `ha/auto-garden.yaml` | HA package: schedule, alerts, tunables |
| `scad/` | Printed parts. Empty until the balcony is measured |

## Status

Nothing has been bought, built, flashed or planted.

- [x] Growing plan, fall 2026 through spring 2027
- [x] Build plan and parts list
- [x] ESPHome config with on-device interlocks
- [x] Home Assistant package with schedule and alerts
- [ ] Measure the balcony — dimensions, railing profile, lease weight limit
- [ ] Confirm whether the balcony is covered (changes the rain-skip logic)
- [ ] Buy plants and hand-water for two weeks before automating
- [ ] Calibrate the ultrasonic against measured 1 L increments
- [ ] Calibrate the soil probes in air and in water
- [ ] Replace the placeholder weather, rain and notify entities in `ha/`
- [ ] Model the printed parts once dimensions exist — PETG or ASA, **not PLA**
