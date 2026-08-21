# Shenzhen Sourcing — October 2026

Buying notes for the `printechs` projects on a Shenzhen trip.
Priority is `auto-shades`; `auto-garden` parts are a cheap add-on
once you are already standing there.

Prices are approximate RMB at stall level, late 2026. Treat them
as an order of magnitude, not a quote.

---

## Where

**Huaqiangbei (华强北), Futian District.** Metro lines 1, 2, 7 and
8 all serve it; get off at Huaqiangbei station. It is the largest
electronics market in China and the reason this trip is worth
planning around at all — roughly 1.45 km² of it, along a ~930 m
pedestrian spine.

The district splits into three bands, and only one of them is
what you want:

| Band | Contains | Useful to you? |
|---|---|---|
| **South** | Components, PC/DIY, B2B — **SEG Plaza**, Baohua Building | **Yes. This is the trip.** |
| **Middle** | Phones, finished consumer goods — Huaqiang Electronic World, Yuanwang, Mingtong | Marginal. Cables, chargers, tools |
| **North** | Fashion, food, general retail | No |

### SEG Plaza (赛格广场)

The historic centre and the single building to prioritise. 22
storeys, roughly:

- **1–2F — electronic components.** Resistors, caps, ICs,
  connectors, wire, modules, sensors. **This is your floor.**
- **3F, 5F, 6F** — computer DIY, peripherals, consumables.
  Relevant to the homelab, not to the blinds.
- **4F** — branded finished products.
- **7–10F** — software, comms, network, security, AV.

Huaqiang Electronic World next door is a second, similar
components market — worth a pass if 1–2F of SEG doesn't have
something, but do not double the walking on principle.

**Budget:** 2–3 hours for SEG plus one adjacent building; 4–6
hours to do all three anchor towers properly. Go on a **weekday
morning**. Most stalls run roughly 10:00–18:00 and the wholesale
floors thin out late in the day and on Sundays.

---

## Do this before you fly

You move in mid-September; the trip is October. Use that.

1. **Measure the real bead chain.** Bead diameter and pitch are
   still placeholders in `auto-shades/scad/params.scad`. Ten beads
   against a ruler, divided by ten, is enough.
2. **Breadboard one blind unit** with whatever you can get
   locally, and check the blind actually turns. If a 28BYJ-48
   stalls on a stiff blind, you want to discover that *before*
   buying five of them, because the fix is a NEMA-11 and a
   different driver — and Huaqiangbei is the best place on earth
   to buy that instead.
3. Decide TMC2209 vs. the bundled ULN2003. If you have not done
   the unipolar-to-bipolar motor mod by then, buy both. They are
   pennies.

---

## Shopping list — auto-shades (priority)

Three windows plus spares. Everything here is light, small, and
legal to fly home.

| Item | Qty | Approx. RMB each | Notes |
|---|---|---|---|
| 28BYJ-48 5V stepper | 5–6 | ¥6–12 | Usually bundled with a ULN2003 board. Buy the bundle |
| TMC2209 v1.2 driver | 5 | ¥8–18 | Check for a heatsink included |
| ESP32-C3 SuperMini | 5 | ¥10–18 | Cheaper here than anywhere |
| USB-C breakout, 5V out | 5 | ¥2–4 | |
| 12mm panel-mount momentary button | 10 | ¥3–6 | Pick the feel in person — this is a real advantage of buying physically |
| JST-XH pigtails / connector kit | 1 kit | ¥25–50 | So the front-panel button unplugs |
| Dupont wire set, M-F | 1 kit | ¥15–25 | |
| Heat shrink assortment | 1 kit | ¥20–30 | |
| M3 self-tapping screws | assortment | ¥25–40 | Hardware is cheap here and heavy to ship |
| Reed switch, NO | 5 | ¥2–5 | The optional endstop upgrade. Buy them; you will want re-homing eventually |

That whole list is plausibly **under ¥400 (~$55)** against ~$92 of
core electronics in the build plan. The saving is real but modest
— the actual win is the next section.

## Shopping list — auto-garden (cheap add-on)

Bulkier, but still hand-luggage scale, and much cheaper here.

| Item | Qty | Approx. RMB |
|---|---|---|
| 12V self-priming diaphragm pump, 1.5–2 L/min | 1–2 | ¥35–70 |
| 12V normally-closed solenoid valve, 1/2" | 2 | ¥25–45 |
| YF-S401 flow sensor | 2 | ¥12–20 |
| JSN-SR04T / AJ-SR04M waterproof ultrasonic | 2 | ¥15–25 |
| Float switch, side-mount | 2–4 | ¥5–10 |
| BME280 module | 2 | ¥12–20 |
| Capacitive soil probes | 5 | ¥5–8 |
| DC-DC buck (MP1584 / LM2596) | 5 | ¥3–6 |
| Logic-level MOSFET modules | 2 | ¥8–15 |
| Cable glands, PG7/PG9 | assortment | ¥20–30 |

Skip the IP65 enclosure and the tubing — bulky, heavy, and no
cheaper than buying in NJ.

## Tools — the actual reason to go

This is where Huaqiangbei genuinely beats ordering online, because
you can hold the thing before buying it.

- **T12 soldering station** (Quicko/Sequre/KSGER). ¥150–300 for
  something that outperforms a $150 US iron.
- **Hot air rework, 858D-class.** ¥120–250.
- **Digital calipers** (Guanglu is the reliable domestic brand).
  ¥40–120. Buy a pair *now* in NJ anyway if you don't have one —
  you need it in September, not October.
- **Bench PSU** — a Riden RD6006-class unit is ¥250–450. Very
  useful for setting the TMC2209 current limit and for anything
  12V in the garden build.
- **USB power meter** (FNIRSI). ¥60–150.
- **Handheld oscilloscope** (FNIRSI/Hantek). ¥250–600. Nice to
  have, not needed for either project.

**Voltage warning:** anything with a mains cord sold domestically
is **220V**. Soldering stations and bench supplies are frequently
universal-input, but *check the label on the unit itself* before
buying. If it says 220V only, you are buying a step-up transformer
too, and it stops being a bargain.

---

## Homelab, since you'll be there anyway

| Buy | Don't buy |
|---|---|
| SFP+ / SFP28 transceivers and DAC cables — dramatically cheaper | **SSDs, NVMe, RAM.** The single most counterfeited and re-labelled category in the market. Not worth the risk |
| 2.5GbE and 10GbE switches | Anything branded that seems too cheap |
| Used enterprise NICs, cables, rails | Sealed "retail box" name-brand gear |
| Orange Pi / Radxa SBCs (both Shenzhen companies) | |
| USB-C PD chargers and cables | |

Mini-PC / N100-class NAS boards (CWWK, Topton and similar) are
Shenzhen products but are mostly an online trade; the DIY floors
of SEG (3F/5F/6F) are where to look if you want one in hand.

**On buying a 3D printer:** tempting, and domestic pricing is
genuinely much lower. Don't. Chinese-market units are 220V, the
warranty does not follow you, and you would be carrying it home
in luggage. The library at $0.10/g remains the right answer for
these projects.

---

## Practical

**Payment.** Alipay and WeChat Pay both let foreign Visa/Mastercard/
Amex link directly now, with passport verification — do the setup
**before you fly**, and turn any VPN **off** before paying or risk
control may freeze the account. Note the fee: foreign-card spend is
free up to **¥200/day**, and **3% above that**. On a components
shopping day you will blow past ¥200 easily, so **carry cash**.
Many stalls prefer it anyway.

**Bargaining is expected**, but keep it proportionate. On a ¥10
module you are haggling over pennies and wasting the seller's time;
on a ¥300 soldering station, ask. Buying five of something is
itself the lever — quantity moves the price more than arguing does.

**MOQ.** Many stalls are wholesale-first and will quote per-tray or
per-reel. Asking for one of something sometimes gets a shrug.
Buying in fives is both what you want and what makes you a
worthwhile customer.

**Language.** Assume minimal English. **Part numbers are the
universal language** — write "TMC2209 v1.2 ×5", "28BYJ-48 5V ×6"
on your phone in large text and point. A translation app handles
the rest. Photos of the exact module work even better.

**Counterfeits.** Real, and concentrated in branded silicon,
storage, and name-brand tools. Generic modules and passives are
generally what they claim to be. Buy storage at home.

**Flying back.** LiPo/li-ion cells must be **carry-on only**, under
100 Wh each, with terminals taped — do not put them in checked
baggage. Soldering irons and hand tools go in checked. Loose
components are fine; a suitcase of a hundred identical modules
starts to look commercial to customs, so keep quantities sane and
keep receipts.

---

## Non-electronics, matched to interests

- **OCT-LOFT (华侨城创意文化园)**, Nanshan — repurposed factory
  complex, design shops, bookstores, coffee. The low-key
  counterweight to a day in SEG Plaza.
- **Shenzhen Bay Park** — long uninterrupted waterfront path,
  the obvious place to get a run in. Talent Park and Lianhuashan
  are the other good options.
- **Dafen Oil Painting Village**, Longgang — an entire district of
  reproduction painting workshops. Worth seeing once.
- Makerspaces (Chaihuo / x.factory and others) exist in Shenzhen
  but move and change; check current status close to the trip
  rather than trusting an address from a blog post.

---

## The honest caveat

For small quantities of generic modules, **Taobao delivered to your
hotel is often cheaper than the stall price in Huaqiangbei**, and
same-day or next-day within Shenzhen. Street-level retail carries a
markup over the wholesale trade that the market actually exists
for.

What Huaqiangbei is genuinely better at:

- **Tools** — holding it, feeling the switch, comparing three side by side
- **Connectors and mechanical bits** — where you don't know the exact
  part number and need to point at a wall of them
- **Immediacy** — walk out with it
- **Being there** — which is a legitimate reason on its own

Plan for one focused morning at SEG, not three days of it.
