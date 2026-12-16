# Specifications

A USB-powered time-of-flight sensor that sits in a cat-food hopper lid and reports how full the hopper is to Home Assistant. The sensor looks straight down at the kibble. A large distance means the hopper is empty. A small distance means it is full.

The electronics are an ESP32-S3 Super Mini (chip marking ESP32-S3FH4R2) and a purple GY-VL53L0XV2 (VL53L0X) breakout. Both boards live in one printed rectangular case. The sensor sits on the bottom, looking down through a threaded pipe that passes through a hole in the hopper lid. A printed hex nut clamps the lid against the case. USB-C comes out the side.

## Bill of materials

| Qty | Part | What to buy | Notes |
| --- | --- | --- | --- |
| 1 | ESP32-S3 Super Mini | Search "ESP32-S3 Super Mini" or "ESP32 S3 SuperMini". The board measured here is 23.5 × 18.25 mm, 1.2 mm thick, USB-C on one short edge sticking out 2 mm, chip on top 1 mm thick. Marking ESP32-S3FH4R2: 4 MB flash, 2 MB quad PSRAM. Not the ESP32-C3 Super Mini. | [Pinout](https://olerast.com/en/tools/pinout/esp32-s3-supermini), [chiptron](https://chiptron.eu/pinouts/esp32-s3-super-mini-pinout/) |
| 1 | VL53L0X breakout | Search "GY-VL53L0XV2" or "VL53L0X V2". Purple PCB. The board measured here has a 12.75 × 16 mm body, 5 mm rounded tabs on the short ends, 3.35 mm holes 20 mm apart, and a 5.25 × 3.25 mm can. Header VIN GND SCL SDA GPIO1 XSHUT. | Not the GY-530. Chip page: [ST VL53L0X](https://www.st.com/en/imaging-and-photonics-solutions/vl53l0x.html) |
| 1 | USB-C cable | Data-capable, not charge-only | Powers the board and does the first flash |
| 4 | 28 AWG silicone wire, 60 mm | Red, black, blue, yellow | |
| 4 | M2.5 × 8 mm self-tapping pan head | Cover | |
| 2 | M3 × 6 mm self-tapping pan head | Sensor tabs | Through the 3.35 mm holes into the floor pilots |

No battery, no extra regulator, no level shifter. The Super Mini can charge a Li-Po on pads underneath; this build does not use that.

## Electrical

| | |
| --- | --- |
| Power | USB-C only, 5 V from the cable. Do not feed the `5V` pin while USB is plugged in; on this board `5V` is VBUS, and there is no ideal diode. |
| Logic | 3.3 V. No pin is 5 V tolerant. |
| Sensor supply | `VIN` on the module, fed from the Super Mini `3V3` pin. The chip itself wants 2.6–3.5 V (typ. 2.8 V). The breakout has a small regulator and is sold as 2.8–5.5 V in, so 3.3 V is inside both ranges. Feeding it 5 V is unnecessary and puts `XSHUT` / `GPIO1` (often not level-shifted) above the chip's I/O range. |
| Bus | I²C, 7-bit address `0x29`, 400 kHz. Pull-ups are on the module. ESP32 internal pull-ups stay enabled; in parallel with the module's resistors this is still a normal pull-up for a few centimetres of wire. |
| `XSHUT`, `GPIO1` | Leave open. `XSHUT` is internally pulled up, so the chip runs. `GPIO1` is the "measurement ready" interrupt and is not used. |
| Status LED | GPIO48. A WS2812 (GRB) and a red LED share the pin, so they cannot be driven separately. ESPHome exposes it as a light, off by default. It is not a `status_led` GPIO. |
| USB | Native USB Serial/JTAG on GPIO19 (D−) and GPIO20 (D+), which are not on the headers. Logs and flashing use the USB-C port. |
| Flash / PSRAM | ESP32-S3FH4R2 is 4 MB flash and 2 MB quad PSRAM, both in the package. The config sets `flash_size: 4MB`, `flash_mode: qio`, `psram: mode: quad`, and `board_build.arduino.memory_type: qio_qspi`. Octal (OPI) PSRAM boot-loops this chip. |

### Pins that must stay free

ESP32-S3 strapping pins are GPIO0, GPIO3, GPIO45, and GPIO46 (Espressif datasheet, strapping section). GPIO0 is the BOOT button and is not broken out. GPIO3 is on the TX edge of the header; leave it open. GPIO45 and GPIO46 are bottom pads; GPIO45 must stay low at reset (VDD_SPI), and GPIO46 must stay low or floating. GPIO19 and GPIO20 are USB D− and D+ and are not broken out.

I²C is GPIO8 (SDA) and GPIO9 (SCL). Those are the Arduino defaults on this module, they are on the header, and they are not strapping pins. Full map: [wiring](wiring.md).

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
| Package on the datasheet | 4.40 × 2.40 × 1.00 mm | DS11555 |
| Can on this module | 5.25 × 3.25 mm | Measured. Larger than the datasheet outline; the height was not remeasured, so the model still uses 1.00 mm |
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
- **Near distances are the sloppy ones.** A full hopper piles kibble against the snout. The optical face is 2 mm above the lid face and the pipe is 10 mm below that face, so the pipe tip is 12 mm from the window. That is inside the unreliable region below ~30 mm. Treat "100%" as "closer than `full_mm`", not as a precise volume. The empty end of the scale is the one this sensor is good at, and that is the alert that matters.
- **No cover glass.** The aperture is open. A random window in front of a VL53L0X adds crosstalk and a range bias (ST application note AN4907). An open hole avoids that, and it avoids a plastic that may not pass 940 nm. Dust will land on the can. Wipe it when the empty reading drifts. Do not tape the hole shut.
- **A cat in the hopper** looks like a sudden "full". The 45 s debounce is the filter for that. If your cat lingers, raise `delayed_on`.
- **Out of range is reported as empty**, after the filters and the debounce. That is the fail-safe: a hopper deeper than the sensor can see, or a sensor caked in dust, raises the same alert as an empty hopper.

The firmware samples every 5 s, takes a 5-sample median, then a 3-sample moving average, with a 100 ms timing budget (the datasheet's 33 ms default is noisier; 200 ms would be a bit quieter and is still fine at this sample rate).

## Calibration

Do this with the case in the lid you will actually use. The number you store includes the snout, the lid, and the aim. A bench measurement will not match.

1. Empty the hopper. Close the lid. Read `sensor.cat_hopper_distance` (millimetres).
2. Set the **Empty distance** number to that reading.
3. Fill the hopper the way you normally do. Read the distance again.
4. Set the **Full distance** number to that reading. It must be at least 10 mm less than the empty distance or the fill template goes unavailable on purpose.
5. Watch **Fill** go from about 100% (full) to about 0% (empty). If a heaped hopper sticks at a floor value, that floor value *is* your full distance. Do not chase a number below what the sensor will actually report.
6. **Low threshold** defaults to 20%, **Empty threshold** to 8%. **Threshold hysteresis** defaults to 8 points: Empty clears only after the fill climbs 8 points back above the threshold. The 45 s / 30 s time delays are in the YAML, not in these numbers.

If the empty hopper reads unavailable rather than a large distance, the bottom is out of range or too dark. Confirm `long_range: true` (it is, by default). A hopper much deeper than about 80 cm of dark kibble may simply be beyond this sensor.

## Power

The board is powered only from USB-C. There is no sleep schedule: it stays on Wi-Fi and ranges every 5 s.

Chip currents, not board currents. The S3 datasheet's Wi-Fi table was measured on parts without in-package PSRAM; an FH4R2 can draw a little more.

| | | Source |
| --- | --- | --- |
| ESP32-S3 Wi-Fi TX, 802.11n HT20 MCS7 @ 18.5 dBm | 283 mA peak | ESP32-S3 datasheet v2.2, Table 5-7, 3.3 V, 100% duty |
| ESP32-S3 Wi-Fi TX, 802.11b 1 Mbps @ 21 dBm | 340 mA peak | same table |
| ESP32-S3 Wi-Fi RX, HT20 | 88 mA | same table |
| VL53L0X active ranging, 33 ms budget | 19 mA average, 40 mA peak | DS11555 §5.4 |
| VL53L0X hardware standby | 5 µA typical | DS11555 §5.4 |

The Super Mini adds an LDO, a charge LED, and the GPIO48 LEDs. No vendor publishes a board-level current, and this repo does not include a measurement. A USB port rated for 500 mA covers the radio peak plus the sensor peak. Average draw while associated is the radio's mix of receive and modem-sleep, plus a short ranging pulse every 5 s. It is not a battery project.

`wifi: power_save_mode: NONE` keeps the Home Assistant API from dropping off a sleepy radio. That costs a bit of average current and is the right trade on USB.

## Mechanical dimensions and where they came from

The case is parametric millimetres in [`hardware/cat-hopper-case.scad`](../hardware/cat-hopper-case.scad). These are the numbers it was drawn to.

### Measured on the parts, and used as nominal

| Item | Value | How it is used |
| --- | --- | --- |
| VL53L0X PCB body | 12.75 × 16 mm | 16 mm runs between the short ends (case X). 12.75 mm is the short-end length (case Y) |
| Mounting tabs | 5 mm wide, on the two short ends | See the interpretation below. Overall length comes out to 25 mm |
| Tab holes | 3.35 mm, centers 20 mm apart | M3 clearance. Pilots in the floor are 2.50 mm |
| VL53L0X can | 5.25 × 3.25 mm, center 8.5 mm from the header long edge and 8 mm from a short side | The case is shifted so this chip, not the PCB, is on the pipe axis |
| Header pocket | 2 mm deep under the pin row | Tails longer than 2 mm have to be trimmed |
| ESP32-S3 PCB | 23.5 × 18.25 × 1.2 mm | Sits on a 1.8 mm ledge. The board is shifted to y = 2.125 mm, the same center as the sensor body, so the ledge clears the drop-in path on both sides |
| USB-C overhang | 2 mm past the PCB edge | Sets where the stadium sits in the wall |
| Chip on the ESP32 | 1 mm thick, and the cover leg is centered 8 mm from the end opposite USB | The 5 mm leg lands there |

### Tab outline, and the choices that go with the measurements

The 5 mm figure is read as the width of each tab, across the short end, not as how far the tab sticks out. The holes are 20 mm apart and the body is 16 mm along that axis, so each hole center is 2 mm past the body. A rounded end whose diameter is the 5 mm width is a 2.5 mm radius circle on the hole. The tab then sticks out 2 + 2.5 = 4.5 mm, and the board is 25 mm end to end. The neck between the hole and the body, along the centerline, is 2.0 − 3.35/2 = 0.325 mm. That neck is on the module, not a printed wall.

"8 mm from a short side" of a 16 mm body is the center of that axis, so the chip is centered along the length and offset only across the width. The header edge is placed on +Y, the same side as the ESP32's 3V3/GND/GPIO8/GPIO9 edge. Local to the sensor, the chip is 2.125 mm off the body center toward the edge opposite the header, so the body center sits at case y = +2.125 mm and the chip sits at y = 0.

The 5.25 mm side of the can is drawn along X (the 16 mm axis) and the 3.25 mm side along Y. The measurement does not say which way the rectangle lies. `chip_long_along_x = false` swaps the aperture. The window is the package plus 0.50 mm a side: 6.25 × 4.25 mm with the default orientation.

### Still estimated

| Item | Value used | Why it is an estimate |
| --- | --- | --- |
| VL53L0X PCB thickness | 1.6 mm | Not remeasured. The snaps assume it |
| VL53L0X can height | 1.00 mm | Datasheet. The footprint was measured; the height was not. It sets where the cone starts |
| Parts on the back of the sensor | 2.0 mm keepout | Not measured. The ledge is higher than this, and higher than a ~2.4 mm M3 pan head sitting on the tab |
| USB-C shell outline | 8.94 × 3.26 mm, bottom of the shell on the PCB top, centered on the short edge | The receptacle outline and the usual seating. The 2 mm overhang and the 1.2 mm PCB were measured; this stack was not |
| USB-C shell length | 7.35 mm along the board | Not measured. A Type-C receptacle with that shell is commonly 7.35 mm, inside the 7.3–7.5 mm range. On-board depth is 7.35 − 2.00 = 5.35 mm. A 7.50 mm shell would move the buttons 0.15 mm toward the antenna |
| Which side is BOOT | TX edge, −Y | Still the besi silkscreen, not remeasured. RESET is the 5V edge, +Y |
| Button height | 2.4 mm above the PCB | Not on the footprint. The guide tube stays this far above the PCB, plus a 0.8 mm gap, so a shorter button is still reached by the paperclip |
| M3 pilot | 2.50 mm | A normal self-tap pilot for M3 in plastic, not a measured hole |

### Case

One rectangular box. USB-C is on the −X side. The pipe axis is the VL53L0X chip.

| | |
| --- | --- |
| Body above the lid face | 36.6 × 38.7 × 15.06 mm |
| Pipe | 10 mm long, 25 mm crest diameter, 18 mm bore |
| Walls | 1.8 mm. ESP32 edge clearance `tol` is 0.30 mm (0.15 mm a side) |
| Sensor seat | 3.0 mm above the lid face. Optical face is 1.0 mm below that (the can height, estimated) |
| ESP32 ledge | 9.6 mm above the lid face. Under it: 1.6 mm PCB (estimated), 2.0 mm part keepout, 3.0 mm for wires and the screw heads |

The optical window is 6.25 × 4.25 mm at the can and opens at 15°, which is the 12.5° field-of-view half-angle plus 2.5°. Over the 10 mm pipe plus the floor, that cone's corner sits on a circle of radius 8.18 mm. The bore is 18 mm across (radius 9 mm), so the cone clears the wall by about 0.8 mm. The thread root is 22.83 mm across, which still leaves about 2.4 mm of wall outside the bore. The round bore stops at the lid face. Carrying an 18 mm cylinder up into the floor would meet the header pocket, because the pin row is inside that radius. The cone through the floor is much smaller, so the top of the pipe has a ledge around the window.

The header pocket is 14 mm long and 3.4 mm in from the header edge, 2 mm deep, so 1 mm of floor remains under the pins. It does not meet the 6.25 × 4.25 mm window. The M3 pilots are at a radius of 10.22 mm from the pipe axis and stop at z = 1.0 mm. A pilot drilled down into the pipe would break into the bore; these do not.

### How the boards are held

Sensor: two snaps on the long edge opposite the header, plus an M3 self-tapper through each 3.35 mm tab hole into a 2.50 mm pilot. The snaps hold the board while the screws go in. The screws are the clamp.

ESP32: a ledge, not a floor. The sensor has to go in first, from the top, so the middle of the frame is open. The ESP32 is centered at y = 2.125 mm, the same center as the sensor body. Each of its long edges then hangs 2.75 mm past the 12.75 mm sensor. The ledge uses 1.8 mm of that (`esp_lip`) and leaves 0.95 mm so the board can pass. The opening between the ledges runs from y = −5.2 mm to y = 9.45 mm (14.65 mm). In X it is the whole cavity, from the USB wall to the far wall, which clears the 25 mm tab-to-tab length with 5.5 mm to spare on the USB side and 2.5 mm on the antenna side. Both M3 screws (x = ±10 mm, y = 2.125 mm) are in that opening.

The ledge is 1.4 mm thick where it is flat, and the 1.8 mm it sticks out past the rail under it is a 45° chamfer, so the overhang prints with the pipe on the bed and no supports. A 1.1 mm wall, only as tall as the 1.2 mm PCB, stands 0.15 mm outside each long edge and keeps the board from sliding sideways. The USB end has no wall and no crossbar. A crossbar there would have to bridge the 14.65 mm opening, and a printable chamfer under a span that wide would fill the hole the sensor uses.

The rear stop is two blocks at the antenna corners, not a wall across the opening. The sensor tabs reach x = 12.5 mm and the ESP32 ends at x = 5.55 mm, so a full-width wall at the antenna edge would stop the sensor on the way in. Each block bears on 1.8 mm of the antenna edge. The face is at x = 5.80 mm, 0.25 mm behind the PCB (`esp_rear_gap`). Pushing a plug in slides the board that far and then the case takes the load.

Wires are soldered after the sensor is screwed down and before the ESP32 is set on the ledge. They loop in the open middle. There is no floor and no wire slot under the ESP32.

The cover stops the board popping up with one leg. It is 5 mm in diameter, centered on the chip, 8 mm from the antenna edge (case x = −2.45 mm, y = 2.125 mm, the ESP32 centerline). The leg is 3.61 mm long. `chip_leg_gap` is −0.35 mm, so the end is 0.35 mm past the 1 mm chip top and the cover screws press the module down. That is 0.5 mm longer than the earlier leg, which stopped 0.15 mm short of the chip.

Cover screws: four M2.5 × 8 mm self-tapping pan heads into corner bosses at (± the USB and antenna ends, |y| = 12.8 mm). Pilot 2.05 mm, boss 6.4 mm across, 7 mm of thread. The cover has 2.8 mm clearance holes and a 5.2 × 2.2 mm counterbore.

### USB-C opening

The through-hole is a stadium, 9.44 mm wide and 3.76 mm tall. That is the 8.94 × 3.26 mm shell plus 0.50 mm (`usb_extra`). A second, larger stadium is only the outer 0.85 mm of the wall, so the plug nose has a lead-in.

The shell face sits `usb_proud` (0.15 mm) outside the outer wall. With the measured 2 mm overhang and a 1.8 mm wall, the PCB's USB edge is 0.05 mm inside the inner face (x = −17.95 mm).

| | |
| --- | --- |
| Lateral | y = 2.125 mm. The shell is centered on the ESP32, and the ESP32 is centered on the sensor body rather than on the pipe |
| Height of the opening center | 12.43 mm above the lid face |
| Above the ESP32 seat | 2.83 mm. Seat 9.60 mm, plus the 1.20 mm PCB, plus half of the 3.26 mm shell. The opening is 0.25 mm larger than the shell on every side |
| Wall in front of the shell | The shell crosses the 1.8 mm wall and stands 0.15 mm proud |

### Thread, nut, and lid

ISO-like 60° profile, single start, generated in the OpenSCAD file (no third-party thread library). Fundamental triangle height H = (√3/2) × pitch, tooth depth (5/8)H.

| | Default |
| --- | --- |
| Major (crest) diameter | 25 mm |
| Pitch | 2 mm |
| Tooth depth | 1.083 mm |
| Root diameter | 22.83 mm |
| Nut across flats | 32 mm |
| Nut thickness | 5 mm |
| Radial clearance, nut only | 0.25 mm (`thread_clearance`). The pipe crests stay at 25 mm; the nut is the loose part |
| Lid hole | 25.8 mm (`pipe_od` + `lid_hole_clearance` 0.8 mm) |
| Maximum lid thickness | 5 mm. The pipe is 10 mm and the nut needs its full 5 mm of thread past the lid |

`hardware/stl/test_lid.stl` is an 84 mm plate, `lid_thickness` thick (default 3 mm), with that 25.8 mm hole.

### Paperclip access to BOOT and RESET

The cover has a 1.35 mm hole (`clip_d`) over each button, with a short guide tube on the inside. The tube ends `button_gap` (0.80 mm) above the actuator. With the estimated 2.4 mm actuator the tube is about 1.1 mm long. The cover prints plate-down, tubes and legs upward. B and R are engraved on the outside face.

The buttons were measured on the board: one on each side of the USB-C shell, centered on that side's edge, about 3 mm behind the shell's inner end. The shell is 8.94 mm wide, so the edges are 4.47 mm either side of the connector center. The connector center is the ESP32 centerline, case y = 2.125 mm. The shell sticks out 2 mm. Its length is taken as 7.35 mm, so 5.35 mm of it sits on the PCB and the buttons are 8.35 mm from the PCB's USB edge. Case x of both holes is −17.95 + 8.35 = −9.60 mm.

The cover is drawn in case coordinates and then mirrored in Y. Turning it over about the case X axis mirrors Y again, so the holes, the chip leg, the screw holes and the USB notch all land back on those case coordinates. The notch is centered on y = 2.125, the same line as the USB opening and as the midpoint of the two holes. OpenSCAD checks that midpoint on every render.

The guide tube is 3.15 mm across. Its nearest point is 1.4 mm clear of the back of the shell and about 4.4 mm clear of the 5 mm chip leg.

| Button | From the USB edge of the PCB | Board Y | Case Y | Side |
| --- | --- | --- | --- | --- |
| BOOT | 8.35 mm | −4.47 mm | −2.345 mm | TX edge. Which side is BOOT is still the besi silkscreen |
| RESET | 8.35 mm | +4.47 mm | +6.595 mm | 5V edge |

`button_h` (2.4 mm) is still a guess. If a tube lands on the button, increase `button_h` or `button_gap`.
