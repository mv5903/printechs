# Auto-Garden — Build Plan

Automated drip irrigation for a south-east balcony in NJ, from a
single tank, controlled by an ESP32 running ESPHome and exposed to
Home Assistant. Local only, no cloud, no subscription.

**Scope:** one tank, one pump, one zone at first, wired and coded
for four. **Estimated total:** ~$290 for a complete phase-1 build
including pots and soil, of which ~$160 is the irrigation system
itself and is spent once.

Plant choices, calendar and per-crop water demand are in
[`growing-plan.md`](growing-plan.md).

---

## How it works

A sealed 5 gal tank sits on the balcony floor. A 12V self-priming
diaphragm pump draws from it through a 120-mesh filter and pushes
into 1/2" mainline tubing. 1/4" micro-tubing taps off the mainline
to each pot, ending in a 2 L/h pressure-compensating emitter on a
stake.

An ESP32 in an IP65 box switches the pump through a MOSFET,
measures tank level with a waterproof ultrasonic sensor in the
lid, and cross-checks with a low-level float switch that acts as a
hard cutoff. A flow sensor on the pump outlet confirms that water
actually moved. Home Assistant owns the schedule; the ESP32 owns
the safety limits.

**Why a diaphragm pump and not a submersible one.** Pressure-
compensating emitters only compensate above roughly 1 bar. A $6
submersible fountain pump makes about 0.3 bar, so the emitter
nearest the pump delivers more than the one at the end of the run,
and the pots at the end quietly dry out. A self-priming diaphragm
pump makes 1–3 bar, sits outside the tank where it is serviceable,
and makes the emitters behave as advertised. It is the single most
worthwhile $10 in the build.

---

## Parts list

Prices are ballpark for late 2026 and will drift.

### Controller and enclosure

| Item | Qty | What to buy | Est. |
|---|---|---|---|
| Microcontroller | 1 | ESP32-WROOM-32 DevKitC, 30-pin | $9 |
| Enclosure | 1 | IP65 ABS junction box, ~200×120×75mm, clear lid | $14 |
| Cable glands | 8 | PG7/PG9 assortment | $8 |
| Power supply | 1 | 12V 3A, barrel jack, **indoor-rated — keep it inside the box or inside the apartment** | $12 |
| Buck converter | 1 | 12V→5V, MP1584/LM2596 (5-pack) | $7 |
| Switching | 1 | 4-channel high-current MOSFET module, logic-level | $9 |
| Fuse | 1 | Inline blade fuse holder + 3A fuses | $7 |
| Terminal blocks | 1 | WAGO 221 assortment | $9 |
| Flyback diodes | 4 | 1N5822 or similar (pack) | $6 |

### Water handling

| Item | Qty | What to buy | Est. |
|---|---|---|---|
| Tank | 1 | 5 gal **opaque** food-grade water container with a wide screw lid | $22 |
| Pump | 1 | 12V self-priming diaphragm pump, 1.5–2 L/min, ~2 bar | $16 |
| Filter | 1 | 120-mesh inline drip filter, 1/2" | $8 |
| Mainline | 25 ft | 1/2" (16mm) drip tubing, **opaque/black** | $12 |
| Micro tubing | 50 ft | 1/4" drip tubing | $8 |
| Emitters | 20 | 2 L/h pressure-compensating drippers | $10 |
| Fittings | 1 kit | Barbed tees, elbows, end caps, goof plugs, stakes | $12 |
| Zone valves | 0 now, 2 later | 12V normally-closed solenoid, 1/2" | $12 ea |

### Sensors

| Item | Qty | What to buy | Est. |
|---|---|---|---|
| Tank level | 1 | AJ-SR04M / JSN-SR04T waterproof ultrasonic | $9 |
| Low-level cutoff | 1 | Side-mount or vertical float switch (2-pack) | $8 |
| Flow verification | 1 | YF-S401 hall-effect flow sensor | $9 |
| Microclimate | 1 | BME280 temp/humidity/pressure, I²C | $8 |
| Soil moisture | 4 | Capacitive v2.0 (5-pack) — advisory only | $12 |

### Growing (phase 1, seven containers)

| Item | Est. |
|---|---|
| Pots, 1–2 gal, with drainage | $45 |
| Saucers or a common tray — **mandatory** | $20 |
| Container potting mix, 2 cu ft | $18 |
| Transplants and seed | $35 |
| Liquid feed | $10 |

**Running total: about $290**, of which the irrigation system is
~$160 and is a one-time spend. Adding zones later costs ~$12 per
solenoid plus tubing.

**Not on this list:** a multimeter, assumed already owned from the
`auto-shades` build.

---

## Plumbing

```
tank ──► [float switch, low] 
  │
  └──► suction line ──► [120-mesh filter] ──► [diaphragm pump]
                                                    │
                                            [flow sensor]
                                                    │
                                        (later: [zone solenoids])
                                                    │
                                        1/2" mainline around the balcony
                                                    │
                        1/4" micro-tubing taps ──► emitter stakes ──► pots
```

Notes that save a rebuild:

- **Filter goes before the pump, not after.** A diaphragm pump's
  valves are what grit destroys.
- **Run the mainline at or below pot height and cap the far end.**
  A high loop traps air and the last emitters spit.
- **Opaque tubing only.** Clear tubing grows algae in a week of
  sun, and algae is what clogs 2 L/h emitters.
- **One goof plug per unused punch.** You will punch a hole in the
  wrong place; that is what they are for.
- **Stake every emitter.** An emitter lying on the soil surface
  migrates, and eventually waters the floor.

### Tank

- **Opaque, and sealed.** Light grows algae; an open top breeds
  mosquitoes. If the lid must be vented for the ultrasonic sensor,
  cover the vent with fine mesh and drop in a Bti (Mosquito Bits)
  tablet monthly through the summer.
- The ultrasonic sensor mounts in the lid, pointing down a clear
  vertical column — nothing in the beam path, including the
  suction hose. Its **blind zone is roughly 20–25 cm**, so the top
  20 cm of a short tank reads as "full". Mount the sensor on a
  short standoff collar above the lid to push the blind zone above
  the water.
- Fill line marked on the outside, because the sensor calibration
  is derived from it.

---

## Wiring

12V rail from the supply feeds the pump, the solenoids and the
buck converter. The buck feeds the ESP32's 5V pin. **Common ground
throughout** — the single most common failure in a mixed 12V/3.3V
build is a floating sensor ground.

| Function | GPIO | Notes |
|---|---|---|
| Pump | 25 | MOSFET channel 1, flyback diode across the pump |
| Zone valve A | 26 | MOSFET channel 2 (phase 2) |
| Zone valve B | 27 | MOSFET channel 3 (phase 2) |
| Soil-probe power | 19 | MOSFET channel 4 — probes only energised during a read |
| Ultrasonic trigger | 17 | |
| Ultrasonic echo | 16 | AJ-SR04M in mode 1 (no resistor fitted) behaves as HC-SR04 |
| Float switch, low | 23 | Internal pull-up, switch to GND |
| Flow sensor | 18 | Hall pulse output, needs 5V supply and a level shift or a 3.3V-tolerant divider |
| I²C SDA / SCL | 21 / 22 | BME280 |
| Soil moisture 1–4 | 32, 33, 34, 35 | **ADC1 only.** ADC2 is unusable while WiFi is on |
| Status LED | 2 | Onboard |

Deliberate avoidances: GPIO 6–11 are the SPI flash, GPIO 0/12/15
are strapping pins, and GPIO 34–39 are input-only with **no
internal pull-ups** — which is exactly why the float switch is on
23 and not on 34.

### Two rules for the electrics

1. **The 12V supply is indoor-rated.** It goes inside the sealed
   box or inside the apartment, never loose on the balcony, even
   under an overhang. The GFCI protects you; it does not keep the
   brick dry.
2. **Cable glands point down, and every cable has a drip loop**
   below its gland. Water tracks along cable jackets and enters
   enclosures from the top. A gland facing up is a funnel.

---

## Control logic

Split deliberately:

- **Home Assistant owns the schedule** — when to water, how long,
  and whether today's forecast justifies skipping.
- **The ESP32 owns the safety interlocks** — and enforces them
  even with WiFi down.

### Interlocks, enforced on-device

| Guard | Behaviour |
|---|---|
| Low float active | Pump refuses to start; running pump stops immediately |
| Tank level below 8% | Pump refuses to start |
| Maximum runtime, 5 min | Pump stops unconditionally |
| Minimum interval, 30 min | A second start request inside 30 min is ignored |
| API disconnected | Existing cycle finishes and stops; no new cycles begin |

The maximum runtime is the one that matters. Everything else is
a plant dying; that one is water running onto the balcony below
for hours because HA restarted mid-cycle.

### Schedule

Base cycle, per zone, from the table in `growing-plan.md`:

- Fires at **06:00**.
- Duration by month and zone, held in an HA `input_number` per
  zone so it is tunable without reflashing.
- **Skips if** — the tank is below 15%, more than 5 mm of rain
  fell in the last 24 h *and the balcony is uncovered*, the
  advisory soil moisture is above the wet threshold, or an
  overnight freeze is forecast.
- **Alerts on** — tank below 20% (refill soon) and below 10%
  (refill now), flow sensor reporting less than 50% of the volume
  expected for the runtime (clog, air lock, or empty tank), and a
  forecast low below 38 °F, which is the cue to bring rosemary and
  any tender pot indoors.

The freeze alert is worth as much as the watering. Losing a
rosemary to an unwatched November night is the most likely failure
of the whole project.

---

## Build order

1. Measure the balcony. Railing profile, floor area, weight limit
   in the lease. Decide pot positions on paper before buying.
2. Buy and plant first, **water by hand for two weeks.** You learn
   the actual drying rate of your pots in your wind, which is what
   the schedule should be based on rather than a table.
3. Bench-build the electronics indoors: ESP32, MOSFET board, pump
   in a bucket. Confirm the pump primes and the flow sensor counts.
4. Flash ESPHome, confirm the device appears in HA, confirm the
   interlocks by tripping the float by hand.
5. Calibrate the ultrasonic: empty tank, then measured 1 L
   increments, and record the distance-to-litres mapping.
6. Plumb one zone. Run it with the pots removed and watch where
   water lands.
7. Run 10 cycles with saucers in place, checking for runoff.
   Tune the runtime down until there is none.
8. Move the electronics box outside, seal it, run for a week
   watching the flow readings.
9. Add zone valves in spring 2027 when the vegetables go in.

Do not skip step 2. A schedule derived from a table and never
checked against your own balcony is how containers get drowned.

---

## Winterisation — mid-November, not optional

1. Run the pump dry for a few seconds with the suction out of the
   tank to clear the head.
2. Disconnect the mainline and lift it; let it drain off the
   balcony edge into a bucket.
3. Empty the tank completely, dry it, store it upside down.
4. Bring pump, filter, solenoids and the electronics box indoors.
   The ESP32 can stay outside; the water-filled parts cannot.
5. Leave the BME280 running if you want the freeze alerts, which
   you do — the overwintering pots still need them.

---

## Realistic failure modes

| Symptom | Cause, in order of likelihood |
|---|---|
| One pot dry, others fine | Clogged emitter. Pull it, backflush, replace. This is the routine maintenance item |
| All pots dry, pump ran | Air lock or the suction line above the water line. Check flow sensor readings first — they tell you which |
| Pots at the end of the run are drier | Insufficient pressure. Non-compensating emitters, or the pump undersized for the emitter count |
| Water on the balcony floor | Runtime too long, or an emitter off its stake. Reduce runtime by 25% and re-observe |
| Pump runs but no flow, then stops | Tank empty and the float caught it. Working as designed |
| Level reading pinned at "full" | Ultrasonic blind zone. Raise the sensor on its collar |
| Level reading noisy | Sloshing, or the beam clipping the suction hose. Median filter helps; relocating the sensor helps more |
| Moisture probe reads 0% or 100% forever | Corroded. Expected within a season or two. Replace, and confirm the probe power MOSFET is actually switching |
| Green slime in the tubing | Light reached the water. Opaque tubing, opaque tank, and no fertiliser in the tank |
| Mosquito larvae in the tank | Lid seal failed. Bti tablet now, fix the seal |

---

## Printed parts — deferred, not forgotten

This is a print-projects repo, and there are obvious candidates,
but every one of them depends on dimensions that do not exist yet
(railing profile, tank lid thread, chosen pots). `scad/` stays
empty until the balcony is measured.

Candidates, in rough order of value:

1. **Ultrasonic sensor collar** for the tank lid — lifts the
   sensor above its blind zone and seals the opening. The part
   with the clearest justification.
2. **Emitter stakes** sized to the actual tubing, since the bought
   ones are usually loose.
3. **Rail clips** for routing mainline tubing along the railing
   without cable ties.
4. **Enclosure mounting bracket** with a rain shield lip.
5. **Pot risers** to lift containers off their saucers, so roots
   are not sitting in standing water.

All of these live outdoors in summer sun. **PETG or ASA, not
PLA** — and confirm the library stocks it before travelling,
which is the same open question the shades project has.
