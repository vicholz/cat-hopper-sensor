# Cat hopper sensor

A USB-powered time-of-flight sensor for a cat-food hopper. An ESP32-C3 Super Mini and a VL53L0X sit in a printed case in the lid and tell Home Assistant when the hopper is low or empty.

The sensor points straight down. Kibble close to the lid is a full hopper. Kibble far away, or no return at all, is an empty one. Distance is turned into a fill percentage from two calibrations you set in Home Assistant: the empty distance and the full distance.

![Case, USB on the side, threaded pipe below](hardware/preview/case-iso.png)

![Section through the sensor and the pipe](hardware/preview/case-section.png)

![USB-C opening](hardware/preview/case-usb.png)

The project is [CC0 1.0](LICENSE). Hardware, firmware, and drawings are all under the same dedication.

## What you are building

| | |
| --- | --- |
| MCU | ESP32-C3 Super Mini, the ~22.5 × 18 mm board with USB-C on one short edge |
| Sensor | VL53L0X on the purple GY-VL53L0XV2 breakout, ~25 × 10.7 mm, chip facing down |
| Power | USB-C only, out the side of the case |
| Firmware | ESPHome, talking to Home Assistant over the native API |
| Case | One rectangle, 39.6 × 33.6 × 15.7 mm above the lid, with a 10 mm threaded pipe |

The pipe is 25 mm across the crests and has an 18 mm bore. The sensor looks straight down that bore. A 32 mm hex nut, 5 mm thick, screws on from under the lid and clamps it. The lid hole is 25.8 mm. The pipe is only 10 mm long, so the lid cannot be thicker than 5 mm or the nut runs out of thread.

![Looking up the pipe at the sensor window](hardware/preview/case-bottom.png)

The window at the can is 6.2 × 4.0 mm and opens at 15°, wider than the 25° field of view, so the pipe wall does not clip it. That was checked on the exported STL: the axis is empty from the pipe tip through the can pocket.

Two ribs behind the ESP32 take the shove of plugging in a cable. The cover has 1.35 mm holes, marked B and R, with short tubes that guide a paperclip onto BOOT and RESET. Those button positions are estimates from photos of the common Super Mini, not a dimensioned drawing; the four `boot_*` and `rst_*` numbers in the OpenSCAD file move them.

## Bill of materials

| Qty | Part |
| --- | --- |
| 1 | ESP32-C3 Super Mini, 4 MB, USB-C. Not the OLED version. |
| 1 | GY-VL53L0XV2 / "VL53L0X V2" purple breakout, 25 × 10.7 mm, header VIN GND SCL SDA GPIO1 XSHUT. Not a GY-530. |
| 1 | USB-C cable that does data, not charge-only |
| 4 | 60 mm of 28 AWG silicone wire: red, black, blue, yellow |
| 4 | M2.5 × 8 mm self-tapping pan head, for the cover |
| 0–2 | M2 × 6 mm pan head, only if the sensor holes line up |

Full part notes, the electrical spec, the accuracy caveats, and every dimension with its source are in [docs/specifications.md](docs/specifications.md). Several mechanical numbers are estimates. They are listed there, and they are parameters in the OpenSCAD file.

## Wiring

![Wiring](hardware/wiring.svg)

| VL53L0X | ESP32-C3 Super Mini | |
| --- | --- | --- |
| VIN | **3V3** | Not the 5V pin |
| GND | **GND** | |
| SDA | **GPIO6** | |
| SCL | **GPIO7** | |
| GPIO1 | leave open | |
| XSHUT | leave open | Pulled up on the chip |

GPIO8 and GPIO9 are the strapping pins this board uses for the blue LED and the BOOT button. They are the Arduino core's default I²C pins, and they are the wrong pins here. GPIO2 is the other strapping pin and is also left alone. GPIO8 still drives the status LED, because that is where the LED is already wired.

Do not fit pin headers. Solder the four wires and cut the sensor-side tails flush so they do not stick into the aperture. 60 mm is enough. More detail and the pin order along each header: [docs/wiring.md](docs/wiring.md).

```mermaid
flowchart LR
  usb["USB-C 5 V"] --> esp["ESP32-C3 Super Mini"]
  esp -->|"3V3"| vin["VL53L0X VIN"]
  esp -->|"GND"| gnd["VL53L0X GND"]
  esp -->|"GPIO6"| sda["VL53L0X SDA"]
  esp -->|"GPIO7"| scl["VL53L0X SCL"]
```

## Flash

ESPHome 2026.11.2 was used to check this config (`esphome config` reports valid). Any 2025.11 or newer release should load it. The config was not flashed onto hardware here.

```bash
cp firmware/secrets.yaml.example firmware/secrets.yaml
# edit secrets.yaml — the API key in the example is a placeholder
python3 -c "import os,base64; print(base64.b64encode(os.urandom(32)).decode())"

esphome run firmware/cat-hopper.yaml
```

The Super Mini's USB-C port is the ESP32-C3's native USB Serial/JTAG, so logs show up on that cable (`hardware_uart: USB_SERIAL_JTAG`). Flash mode is DIO. These clones often fail to boot if they are written QIO. If the port never enumerates, hold the BOOT button (GPIO9) while plugging the cable in, then release it and run `esphome run` again.

After the first flash, OTA uses the password in `secrets.yaml`. The fallback access point is `cat-hopper-setup` if Wi-Fi does not associate, with the captive portal.

The blue LED on GPIO8 is the status LED: it blinks on a warning and stays on while an error is active.

## Home Assistant

The device shows up in the ESPHome integration.

| Entity | What it is |
| --- | --- |
| `sensor.cat_hopper_distance` | Millimetres to the kibble |
| `sensor.cat_hopper_fill` | 0–100%, from the two distances below |
| `number.cat_hopper_empty_distance` | Calibration, mm, restored across reboots |
| `number.cat_hopper_full_distance` | Calibration, mm |
| `number.cat_hopper_low_threshold` | Default 20% |
| `number.cat_hopper_empty_threshold` | Default 8% |
| `number.cat_hopper_threshold_hysteresis` | Default 8 points |
| `binary_sensor.cat_hopper_empty` | Latched, plus a 45 s on-delay |
| `binary_sensor.cat_hopper_low` | Same treatment |

Names can differ by a word if you change `device_name` or `friendly_name`. Confirm them in Developer tools.

Empty and Low use hysteresis so they do not chatter at the threshold, and a 45 second delay so a cat's head in the beam does not notify you. A reading that stays out of range (no target) is treated as empty after that same delay. The alert does not fire during the first seconds after boot, before any sample exists.

An example automation is in [`firmware/home-assistant-automation.yaml`](firmware/home-assistant-automation.yaml). Point `notify.notify` at a phone.

```yaml
alias: Cat hopper is empty
trigger:
  - platform: state
    entity_id: binary_sensor.cat_hopper_empty
    to: "on"
    for: "00:01:00"
action:
  - action: notify.notify
    data:
      title: Cat hopper empty
      message: The food hopper reads empty.
```

Fill percentage is `(empty_mm - distance_mm) / (empty_mm - full_mm)`, clamped to 0–100. Full distance has to be at least 10 mm below empty distance.

## Print

PETG preferred, PLA acceptable in a cool room. 0.4 mm nozzle, 0.20 mm layers, 4 walls, 20% infill, no supports.

| File | On the printer |
| --- | --- |
| `hardware/stl/case.stl` | Pipe on the bed, open top up. |
| `hardware/stl/cover.stl` | Outer face on the bed, lip up. |
| `hardware/stl/nut.stl` | Flat, hole vertical. |
| `hardware/stl/test_lid.stl` | Flat. 25.8 mm hole, 3 mm thick. |

![Cover](hardware/preview/cover.png)
![Nut](hardware/preview/nut.png)

The cover is held by four M2.5 × 8 mm self-tapping screws into the corner bosses. It does not snap. If the nut is tight on the pipe, raise `thread_clearance` (default 0.25 mm, nut only). The lid cannot be thicker than 5 mm. Printing detail is in [docs/printing-and-assembly.md](docs/printing-and-assembly.md).

## Assemble

1. Flash the board once, so you know USB works before it is boxed.
2. Peel the film off the VL53L0X.
3. Solder the four wires. No headers. Flush-cut the leads on the sensor face.
4. Snap the sensor in, can down, over the rectangular window. Add the M2 screws if they find the holes. The 20 mm hole pitch is estimated; the snaps hold the board either way.
5. Snap the ESP32 in above it, USB connector in the side opening, component side up. Two ribs behind the antenna edge stop the board when a cable is plugged in. They sit beside the sensor, not on it.
6. Tuck the wires into the gap under the ESP32 and screw the cover on with four M2.5 × 8 mm screws. The notch is the USB side. B and R on the cover are paperclip guides to the BOOT and RESET buttons.
7. Pass the pipe through the test lid, or through a 25.8 mm hole in the hopper lid, and tighten the nut until the lid is clamped against the bottom of the case.

## Calibrate

With the case in the lid you will actually use:

1. Empty hopper, lid closed. Read the distance. Write it into **Empty distance**.
2. Fill it the way you normally fill it. Write that distance into **Full distance**.
3. Fill should sit near 100% when full and near 0% when empty.

A full hopper piles kibble against the end of the pipe, closer than the ~30 mm where this sensor is trustworthy, so the top of the scale is coarse. The empty end is the measurement the VL53L0X is good at. Kibble is dark and lumpy, the spot is ~90 mm across at 200 mm, and a wall inside the cone will be what you measure instead of the food. More of that, including the datasheet numbers, is in the [specifications](docs/specifications.md).

If an empty hopper reads unavailable instead of a large distance, the bottom is out of range. Long-range mode is already on. A very deep hopper of dark kibble can be beyond what this part can see, and the alert still fires, because a sustained "no target" counts as empty.

## Repository

```
firmware/cat-hopper.yaml                  ESPHome device config
firmware/secrets.yaml.example             Wi-Fi, API, OTA placeholders
firmware/home-assistant-automation.yaml   Example empty notification
hardware/cat-hopper-case.scad             Case, cover, nut, test lid
hardware/render.sh                        Rebuild STLs and PNGs
hardware/stl/                             case, cover, nut, test_lid
hardware/preview/                         Renders used above
hardware/wiring.svg                       Wiring figure
docs/specifications.md                    BOM, electrical, optics, dimensions
docs/wiring.md                            Pin map and wire length
docs/printing-and-assembly.md             Print settings and fit-up
LICENSE                                   CC0 1.0
```

## What was checked, and what was not

`esphome config firmware/cat-hopper.yaml` is valid on ESPHome 2026.11.2. The STLs are single solids. A ray through the case STL is open from the pipe tip up through the can window, and the USB opening is a through-hole. OpenSCAD 2021.01 produced the meshes and the PNGs.

Not checked: a printed fit, whether the nut actually turns on your printer, a real Super Mini, a real VL53L0X, or a flash. PCB thickness (1.6 mm), the sensor's back-side part height, the 20 mm hole pitch, the 2.2 mm hole diameter, the can being centered, and the USB shell sitting exactly on the PCB top face are the numbers that did not come from a measurement of these parts. They are called out in the [specifications](docs/specifications.md).
