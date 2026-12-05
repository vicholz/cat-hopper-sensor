# Cat hopper sensor

A USB-powered time-of-flight sensor for a cat-food hopper. An ESP32-C3 Super Mini and a VL53L0X sit in a printed case in the lid and tell Home Assistant when the hopper is low or empty.

The sensor points straight down. Kibble close to the lid is a full hopper. Kibble far away, or no return at all, is an empty one. Distance is turned into a fill percentage from two calibrations you set in Home Assistant: the empty distance and the full distance.

![Variant A, USB out the side](hardware/preview/case-a-iso.png)

![Aperture and lid snaps, from below](hardware/preview/case-a-bottom.png)

The project is [CC0 1.0](LICENSE). Hardware, firmware, and drawings are all under the same dedication.

## What you are building

| | |
| --- | --- |
| MCU | ESP32-C3 Super Mini, the ~22.5 × 18 mm board with USB-C on one short edge |
| Sensor | VL53L0X on the purple GY-VL53L0XV2 breakout, ~25 × 10.7 mm |
| Power | USB-C only |
| Firmware | ESPHome, talking to Home Assistant over the native API |
| Case | Three printed variants. The plug that holds the case in the lid is a parameter, because the lid is not specified yet |

A is the one to print unless you already know you need a top cable or a very flat case.

| Variant | Cable | Layout | Body above the lid |
| --- | --- | --- | --- |
| A | Side | ESP32 stacked on the sensor | 35.6 × 27.6 × 16.6 mm |
| B | Top, through the cover | ESP32 standing beside the sensor | 35.6 × 25.9 × 26.8 mm |
| C | Side | Boards side by side | 35.6 × 40.3 × 10.2 mm |

![Variant B](hardware/preview/case-b-iso.png)
![Variant C](hardware/preview/case-c-iso.png)

Snap arms add about 3.4 mm outside the body. The snout passes through the lid and, with the defaults, sticks 3.2 mm into the hopper. Only the sensor can is open to the food. The cone through the snout is wider than the VL53L0X's 25° field of view, so the plastic does not clip the beam.

![Section through variant A](hardware/preview/case-a-section.png)

## Bill of materials

| Qty | Part |
| --- | --- |
| 1 | ESP32-C3 Super Mini, 4 MB, USB-C. Not the OLED version. |
| 1 | GY-VL53L0XV2 / "VL53L0X V2" purple breakout, 25 × 10.7 mm, header VIN GND SCL SDA GPIO1 XSHUT. Not a GY-530. |
| 1 | USB-C cable that does data, not charge-only |
| 4 | 60 mm of 28 AWG silicone wire: red, black, blue, yellow |
| 0–2 | M2 × 6 mm pan head, only if the screw holes line up |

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

Do not fit pin headers. Solder the four wires and cut the sensor-side tails flush so they do not stick into the aperture. 60 mm is enough wire for every variant. More detail and the pin order along each header: [docs/wiring.md](docs/wiring.md).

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
| `hardware/stl/case_a.stl`, `case_b.stl`, `case_c.stl` | Snout on the bed, open top up. Already oriented. |
| `hardware/stl/cover_a.stl` and the matching B or C cover | Plate on the bed, lip up. |
| `hardware/stl/test_lid.stl` | Flat. |

![Cover A](hardware/preview/cover-a.png)
![Test lid](hardware/preview/test-lid.png)

Clearance `tol` is 0.30 mm. If the plug will not enter the test lid, raise `tol` by 0.1 in the OpenSCAD file and reprint the case. The test lid hole is the nominal hole; the plug is the part that shrinks.

### The lid you have not designed yet

The plug is sized for a **3 mm lid with an 18 mm round hole**. When the real lid exists, change these at the top of [`hardware/cat-hopper-case.scad`](hardware/cat-hopper-case.scad) and re-export the case and `test_lid`:

- `lid_hole_shape` — `"round"` or `"rect"`
- `lid_hole_d` — round hole diameter, mm
- `lid_hole_x`, `lid_hole_y` — rectangular hole, mm
- `lid_thickness` — mm
- `plug_protrusion` — how far the snout sticks past the underside, mm
- `tol` — printer clearance, mm

An 18 mm hole keeps the field-of-view cone clear up to about a 6 mm lid. Thicker than that, OpenSCAD stops and tells you to enlarge the hole. Printing, the snap design, and why the sensor is clipped rather than only screwed: [docs/printing-and-assembly.md](docs/printing-and-assembly.md).

## Assemble

1. Flash the board once, so you know USB works before it is boxed.
2. Peel the film off the VL53L0X.
3. Solder the four wires. No headers. Flush-cut the leads on the sensor face.
4. Snap the sensor in, can down, over the rectangular aperture. Add the M2 screws if they find the holes. The hole pitch in the model is 20 mm and that number is estimated; the snaps hold the board either way.
5. Snap the ESP32 in. USB connector in the opening, component side up. On variant B the antenna end goes down into the cradle and the USB connector pokes through the cover.
6. Tuck the wires into the channel between the boards and snap the cover on.
7. Snap the case into the test lid. Later, into the hopper lid.

## Calibrate

With the case in the lid you will actually use:

1. Empty hopper, lid closed. Read the distance. Write it into **Empty distance**.
2. Fill it the way you normally fill it. Write that distance into **Full distance**.
3. Fill should sit near 100% when full and near 0% when empty.

A full hopper piles kibble against the snout, closer than the ~30 mm where this sensor is trustworthy, so the top of the scale is coarse. The empty end is the measurement the VL53L0X is good at. Kibble is dark and lumpy, the spot is ~90 mm across at 200 mm, and a wall inside the cone will be what you measure instead of the food. More of that, including the datasheet numbers, is in the [specifications](docs/specifications.md).

If an empty hopper reads unavailable instead of a large distance, the bottom is out of range. Long-range mode is already on. A very deep hopper of dark kibble can be beyond what this part can see, and the alert still fires, because a sustained "no target" counts as empty.

## Repository

```
firmware/cat-hopper.yaml                  ESPHome device config
firmware/secrets.yaml.example             Wi-Fi, API, OTA placeholders
firmware/home-assistant-automation.yaml   Example empty notification
hardware/cat-hopper-case.scad             All variants, the cover, the test lid
hardware/render.sh                        Rebuild STLs and PNGs
hardware/stl/                             case_a/b/c, cover_a/b/c, test_lid
hardware/preview/                         Renders used above
hardware/wiring.svg                       Wiring figure
docs/specifications.md                    BOM, electrical, optics, dimensions
docs/wiring.md                            Pin map and wire length
docs/printing-and-assembly.md             Print settings and fit-up
LICENSE                                   CC0 1.0
```

## What was checked, and what was not

`esphome config firmware/cat-hopper.yaml` is valid on ESPHome 2026.11.2. The STLs are single solids, the aperture is open, the variant B cradle slot is empty where the ESP32 sits, and the M2 pilots are in the floor. OpenSCAD 2021.01 produced the meshes and the PNGs.

Not checked: a printed fit, a real Super Mini, a real VL53L0X module, or a flash onto hardware. PCB thickness (1.6 mm), the sensor's back-side part height, the 20 mm hole pitch, the 2.2 mm hole diameter, and the can being exactly centred are the dimensions that came from incomplete sources. They are called out in the [specifications](docs/specifications.md) and they are the first things to measure if a board does not drop in.
