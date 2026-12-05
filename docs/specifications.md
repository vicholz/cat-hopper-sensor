# Specifications

A USB-powered time-of-flight sensor that sits in a cat-food hopper lid and reports how full the hopper is to Home Assistant. The sensor looks straight down at the kibble. A large distance means the hopper is empty. A small distance means it is full.

The electronics are an ESP32-C3 Super Mini and a purple GY-VL53L0XV2 (VL53L0X) breakout. Both boards live in a printed case. Only the sensor's emitter/receiver aperture is open to the hopper. The case plugs into a hole in the hopper lid. The hole size is a parameter, because the lid itself is not specified yet.

## Bill of materials

| Qty | Part | What to buy | Notes |
| --- | --- | --- | --- |
| 1 | ESP32-C3 Super Mini | Search "ESP32-C3 Super Mini" or "ESP32 C3 SuperMini". The ~22.5 × 18 mm board with USB-C on one short edge, ceramic antenna opposite, 4 MB flash. Not the 0.42" OLED variant. | [Pinout reference](https://olerast.com/en/tools/pinout/esp32-c3-supermini), [board notes](https://mischianti.org/esp32-c3-super-mini-high-resolution-pinout-datasheet-and-specs/) |
| 1 | VL53L0X breakout | Search "GY-VL53L0XV2" or "VL53L0X V2". Purple PCB, about 25 × 10.7 mm, two mounting holes, 6-pin header VIN GND SCL SDA GPIO1 XSHUT. Silkscreen often reads `VL53L0/1XV2`. | Not the GY-530 (about 10.5 × 13 mm, pins on two sides). That board will not fit. Chip page: [ST VL53L0X](https://www.st.com/en/imaging-and-photonics-solutions/vl53l0x.html) |
| 1 | USB-C cable | Data-capable, not charge-only | Powers the board and does the first flash |
| 4 | 28 AWG silicone wire, 60 mm | Red, black, blue, yellow | Soldered directly. Do not fit pin headers |
| 0–2 | M2 × 6 mm pan-head screw | Optional | Only if the screw pilots line up with your module. See printing notes |

No battery, no extra regulator, no level shifter.

## Electrical

| | |
| --- | --- |
| Power | USB-C only, 5 V from the cable. Do not feed the `5V` pin while USB is plugged in; on this board `5V` is VBUS. |
| Logic | 3.3 V. No pin is 5 V tolerant. |
| Sensor supply | `VIN` on the module, fed from the Super Mini `3V3` pin. The chip itself wants 2.6–3.5 V (typ. 2.8 V). The breakout has a small regulator and is sold as 2.8–5.5 V in, so 3.3 V is inside both ranges. Feeding it 5 V is unnecessary and puts `XSHUT` / `GPIO1` (often not level-shifted) above the chip's I/O range. |
| Bus | I²C, 7-bit address `0x29`, 400 kHz. Pull-ups are on the module. ESP32 internal pull-ups stay enabled; in parallel with the module's resistors this is still a normal pull-up for a few centimetres of wire. |
| `XSHUT`, `GPIO1` | Leave open. `XSHUT` is internally pulled up, so the chip runs. `GPIO1` is the "measurement ready" interrupt and is not used. |
| Status LED | Onboard blue LED on GPIO8, active-low. The red LED is power-only and is not controllable. |
| USB | Native USB Serial/JTAG on GPIO18/GPIO19, which are not on the headers. Logs and flashing use the USB-C port. |

### Pins that must stay free

ESP32-C3 strapping pins are GPIO2, GPIO8, and GPIO9 (Espressif datasheet). GPIO9 low at reset enters the ROM download bootloader; the BOOT button shorts it to ground. GPIO8 also drives the blue LED. GPIO2 should not be pulled down at reset. I²C is on GPIO6 (SDA) and GPIO7 (SCL), which are not strapping pins. GPIO20/GPIO21 (UART0) are left free so boot messages are not loaded down. Full map: [wiring](wiring.md).

## How a reading becomes a fill level

The VL53L0X reports the distance from its window to the nearest surface in its field of view, in millimetres. ESPHome publishes that distance, then a template turns it into a percentage:

```
fill = (empty_mm - distance_mm) / (empty_mm - full_mm) × 100
```

clamped to 0–100. `empty_mm` is the distance measured with the hopper empty (far). `full_mm` is the distance measured when you have filled it the way you actually fill it (near). Both are Home Assistant number entities, so calibration does not need a reflash. Substitutions in the YAML are only the first-boot defaults.

Two binary sensors, Empty and Low, latch with hysteresis (default 8 percentage points) and then a 45 s on-delay / 30 s off-delay. The delay is there because a cat eating puts its head in the beam.

If the sensor returns no target for a sustained period (out of range, or the aperture is blocked), Empty and Low both latch on. A single missed sample does not, because the median filter ignores NaN until the whole window is NaN. The first boot, before any valid sample, stays unknown so plugging the board in does not send an empty alert.

## Range, accuracy, and the things that will be wrong

Numbers below are from the VL53L0X datasheet (DS11555 Rev 6) unless noted. They are for a flat target that fills the field of view, indoors, with no cover glass. Kibble is none of those things.

| Spec | Value | Source |
| --- | --- | --- |
| Field of view | 25° (12.5° half-angle) | DS11555 §6.1 |
| Wavelength | 940 nm | DS11555 |
| Package | 4.40 × 2.40 × 1.00 mm | DS11555 |
| Indoor range, white 88% target, 33 ms | typical 200 cm+, minimum 120 cm | DS11555 Table 12, long-range profile for the "200 cm+" figure |
| Indoor range, gray 17% target, 33 ms | typical 80 cm, minimum 70 cm | DS11555 Table 12 |
| Standard deviation, white, 120 cm, indoor | 4% at 33 ms, 3% at 66 ms | DS11555 §6.3 |
| High-accuracy profile | 200 ms budget, accuracy better than ±3% on the datasheet's target | DS11555 Table 15 |
| Offset drift after a 10 cm calibration | about ±10 mm typical over voltage or over −20 to 70 °C | DS11555 §6.3.3 |
| Minimum distance | No official minimum. Pololu's experience is about 3 cm; below about 4 cm the ST community reports the reading wandering | [Pololu #2490](https://www.pololu.com/product/2490), ST community |

What that means in a hopper:

- **Kibble is a bad target.** It is dark, curved, and does not fill the cone with one flat surface. Expect something closer to the gray-target range than the white-target range, and expect the number to jump by several millimetres as pieces settle. Dark kibble can return "no target" before the datasheet's gray-target distance. The firmware enables the VL53L0X long-range profile for that reason. If the full (near) reading is noisy, set `long_range: false`.
- **The spot is wide.** Diameter ≈ `2 × distance × tan(12.5°)`. At 200 mm the spot is about 90 mm across; at 300 mm about 130 mm. A narrow hopper puts the wall in the cone, and the wall then wins over the kibble. Mount the sensor over the middle of the hopper, not over a corner.
- **Keep it square.** The case aims the sensor straight down. Tilting it walks the spot onto a wall.
- **Near distances are the sloppy ones.** A full hopper piles kibble against the snout. The snout tip, with the default 3 mm lid and 3.2 mm protrusion, is about 8 mm from the optical face, which is inside the unreliable region below ~30 mm. Treat "100%" as "closer than `full_mm`", not as a precise volume. The empty end of the scale is the one this sensor is good at, and that is the alert that matters.
- **No cover glass.** The aperture is open. A random window in front of a VL53L0X adds crosstalk and a range bias (ST application note AN4907). An open hole avoids that, and it avoids a plastic that may not pass 940 nm. Dust will land on the can. Wipe it when the empty reading drifts. Do not tape the hole shut.
- **A cat in the hopper** looks like a sudden "full". The 45 s debounce is the filter for that. If your cat lingers, raise `delayed_on`.
- **Out of range is reported as empty**, after the filters and the debounce. That is the fail-safe: a hopper deeper than the sensor can see, or a sensor caked in dust, raises the same alert as an empty hopper.

The firmware samples every 5 s, takes a 5-sample median, then a 3-sample moving average, with a 100 ms timing budget (the datasheet's 33 ms default is noisier; 200 ms would be a bit quieter and is still fine at this sample rate).

## Calibration

Do this with the case snapped into the lid you will actually use. The number you store includes the snout, the lid, and the aim. A bench measurement will not match.

1. Empty the hopper. Close the lid. Read `sensor.cat_hopper_distance` (millimetres).
2. Set the **Empty distance** number to that reading.
3. Fill the hopper the way you normally do. Read the distance again.
4. Set the **Full distance** number to that reading. It must be at least 10 mm less than the empty distance or the fill template goes unavailable on purpose.
5. Watch **Fill** go from about 100% (full) to about 0% (empty). If a heaped hopper sticks at a floor value, that floor value *is* your full distance. Do not chase a number below what the sensor will actually report.
6. **Low threshold** defaults to 20%, **Empty threshold** to 8%. **Threshold hysteresis** defaults to 8 points: Empty clears only after the fill climbs 8 points back above the threshold. The 45 s / 30 s time delays are in the YAML, not in these numbers.

If the empty hopper reads unavailable rather than a large distance, the bottom is out of range or too dark. Confirm `long_range: true` (it is, by default). A hopper much deeper than about 80 cm of dark kibble may simply be beyond this sensor.

## Power

The board is powered only from USB-C. There is no sleep schedule: it stays on Wi-Fi and ranges every 5 s.

Chip currents, not board currents:

| | | Source |
| --- | --- | --- |
| ESP32-C3 Wi-Fi TX, 802.11n HT20 MCS7 @ 18.5 dBm | 276 mA peak | ESP32-C3 datasheet v2.5, §5.6, 3.3 V, 100% duty |
| ESP32-C3 Wi-Fi TX, 802.11b 1 Mbps @ 21 dBm | 335 mA peak | same table |
| ESP32-C3 Wi-Fi RX, HT20 | 84 mA | same table |
| VL53L0X active ranging, 33 ms budget | 19 mA average, 40 mA peak | DS11555 §5.4 |
| VL53L0X hardware standby | 5 µA typical | DS11555 §5.4 |

The Super Mini adds an LDO and a power LED. No vendor publishes a board-level current for that, and this repo does not include a measurement. A USB port rated for 500 mA covers the radio peak plus the sensor peak. Average draw while associated is the radio's mix of receive and modem-sleep, plus a short ranging pulse every 5 s, plus a few milliamps for the power LED. It is not a battery project.

`wifi: power_save_mode: NONE` keeps the Home Assistant API from dropping off a sleepy radio. That costs a bit of average current and is the right trade on USB.

## Mechanical dimensions and where they came from

The case is parametric millimetres in [`hardware/cat-hopper-case.scad`](../hardware/cat-hopper-case.scad). These are the numbers it was drawn to.

### Published, and used as nominal

| Item | Value | Source |
| --- | --- | --- |
| Super Mini PCB | 22.52 × 18.0 mm | Vendor "hardware setup" sheet ("22.52x18mm"), repeated by [olerast](https://olerast.com/en/tools/pinout/esp32-c3-supermini) and [Mischianti](https://mischianti.org/esp32-c3-super-mini-high-resolution-pinout-datasheet-and-specs/) |
| USB-C shell above the PCB | 3.2 mm tall | [ink.parts SuperMini envelope](https://ink.parts/board/ESP32-C3-SuperMini-Generic), `height-above-pcb` |
| USB-C overhang past the PCB | 0.8 mm on that envelope; about 2 mm in a hands-on writeup, giving a ~24 × 18 mm bounding box | ink.parts `overhang-x-minus`; [sigmdel.ca](https://sigmdel.ca/michel/ha/esp8266/super_mini_esp32c3_en.html) |
| Listed overall height including USB | about 4.1–4.5 mm | Retail listings (iFuture, Make Electronics, Cricklewood). They do not agree with each other |
| VL53L0X module outline | 25 × 10.7 mm, about 4 mm thick without the header | [robiz](https://robiz.net/en-gb/vl53l0x) ("25 × 10.7 × 4 mm including ears, without pin header"); also olerast and Nyereka. A device-library page lists the PCB body as 25 × 10.6 |
| VL53L0X can | 4.40 × 2.40 × 1.00 mm, 25° FoV | DS11555 |
| Module pin order | VIN, GND, SCL, SDA, GPIO1, XSHUT | [olerast](https://olerast.com/en/tools/pinout/vl53l0x-gy-v2) and the [device library](https://shuzhiyucai.cn/maker/smart-hardware/devices/B-PH-026/). The project brief listed XSHUT before GPIO1. Both pins are left open; follow the silkscreen on the board in your hand |

### Estimated, and flagged in the OpenSCAD file

| Item | Value used | Why it is an estimate |
| --- | --- | --- |
| Both PCB thicknesses | 1.6 mm | Standard FR4. The Super Mini height listings (4.1–4.5 mm including a 3.2 mm USB shell) are not consistent with a measured stack-up, so this was not taken from them |
| Sensor back-side parts | 1.4 mm implied, 2.0 mm of case clearance | 4.0 mm module − 1.6 mm PCB − 1.0 mm can. The clearance is deliberately larger than 1.4 mm |
| Mounting-hole pitch | 20 mm centre to centre | [botnroll](https://www.botnroll.com/en/infrared/2531-vl53l0x-time-of-flight-distance-sensor.html) says "Center hole dimensions: 20mm" on a 25 × 10.7 mm module. Read here as the distance between the two holes. There is no dimensioned drawing |
| Mounting-hole diameter | 2.2 mm | Taken from the project brief (M2 / 2.2 mm), not from a drawing. A different VL53L0X module (Adafruit's) measured closer to 2.1 mm; this is not that module |
| Can centred on the PCB | offset 0, 0 | Photos show it near the middle. The opening is 6.2 × 4.0 mm against a 4.4 × 2.4 mm can, so about ±0.9 mm of shift still clears the package. Set `sensor_chip_dx` / `sensor_chip_dy` if yours is off |
| USB shell width | opening 11.2 mm wide × 4.8 mm tall, bezel wall 0.9 mm | Shell is about 9 × 3.3 mm. The bezel is thin so a connector that only overhangs 0.8 mm still reaches the outside face, and one that overhangs 2 mm sticks out a little. Both should mate |

The pin-header row spacing sometimes listed as 15.24 mm is not used. Headers are left off so the case can stay thin.

### Case geometry that follows from those numbers

Global clearance `tol` is 0.30 mm. Board pockets grow by that amount. The plug shrinks by that amount relative to the lid hole.

| | Variant A, side USB, stacked | Variant B, top USB, ESP vertical | Variant C, side USB, side by side |
| --- | --- | --- | --- |
| Body above the lid | 35.6 × 27.6 × 16.6 mm | 35.6 × 25.9 × 26.8 mm | 35.6 × 40.3 × 10.2 mm |
| Cover snap arms | about 3.4 mm outside the body on three sides | same | same |
| Snout past the underside of a 3 mm lid | 3.2 mm | 3.2 mm | 3.2 mm |

The optical opening is 6.2 × 4.0 mm at the can and flares at 15° (the 12.5° field-of-view half-angle plus 2.5°). With the default lid it leaves the snout at about 10.4 × 8.2 mm. The rest of the sensor PCB, including the holes and the regulator, stays behind plastic.

Walls are 1.8 mm. The sensor sits on a floor 3.0 mm above the lid's top face, which leaves 2.5 mm of plastic under an M2 self-tapping pilot (1.65 mm drill, stopped 0.45 mm short of the outside face).

Snaps hold both boards by the PCB outline, which is the dimension vendors actually publish. M2 pilots are also generated, at the estimated 20 mm pitch, so a module whose holes match can be screwed down as well. If a screw misses the hole, measure the real pitch, set `sensor_hole_pitch`, and reprint — or leave the screws out. The snaps do not depend on the holes. Set `use_sensor_screws = false` to omit the pilots. Screws are the more repeatable clamp *if* the pitch is right; the snaps are the retention that survives a wrong pitch. Both are in the model because the pitch is the number we are least sure of.

## Lid interface

The plug is round by default and fits an 18 mm hole in a 3 mm lid, with 0.30 mm of clearance on the diameter (plug OD 17.7 mm). Three tongues in the plug wall flex inward and catch the underside of the lid. A rectangular hole is the other option (`lid_hole_shape = "rect"`, then `lid_hole_x` and `lid_hole_y`).

When the real lid is known, change only these, then re-export the case and `test_lid`:

| Parameter | Default | What it is |
| --- | --- | --- |
| `lid_hole_shape` | `"round"` | `"round"` or `"rect"` |
| `lid_hole_d` | `18` | Round hole diameter, mm |
| `lid_hole_x`, `lid_hole_y` | `28`, `16` | Rectangular hole, mm. Ignored for a round hole |
| `lid_thickness` | `3` | Lid thickness the hooks are spaced for, mm |
| `plug_protrusion` | `3.2` | How far the snout sticks past the underside of the lid, mm |
| `tol` | `0.30` | Printer clearance. Raise it if the plug will not enter |

The default 18 mm hole keeps the cone clear up to roughly a 6 mm lid. Thicker than that and OpenSCAD's `assert` stops the render and tells you how big the hole has to be. A longer snout (`plug_protrusion`) pushes the nearest kibble further from the can, which helps the "full" reading, and it also widens the exit. Same assert.

`hardware/stl/test_lid.stl` is a 90 mm plate of thickness `lid_thickness` with that hole, so the snap can be checked before the hopper lid exists. Reprint it whenever the lid parameters change. The test lid's hole is the nominal hole; the plug is the part that carries `tol`.
