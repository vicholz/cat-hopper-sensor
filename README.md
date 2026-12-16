# Cat hopper sensor

A USB-powered time-of-flight sensor for a cat-food hopper. An ESP32-S3 Super Mini and a VL53L0X sit in a printed case in the lid and tell Home Assistant when the hopper is low or empty.

The sensor points straight down. Kibble close to the lid is a full hopper. Kibble far away, or no return at all, is an empty one. Distance is turned into a fill percentage from two calibrations you set in Home Assistant: the empty distance and the full distance.

![Case, USB on the side, threaded pipe below](hardware/preview/case-iso.png)

![Section through the chip and the pipe](hardware/preview/case-section.png)

![USB-C opening](hardware/preview/case-usb.png)

The project is [CC0 1.0](LICENSE). Hardware, firmware, and drawings are all under the same dedication.

## What you are building

| | |
| --- | --- |
| MCU | ESP32-S3 Super Mini, ESP32-S3FH4R2, 23.5 × 18.25 × 1.2 mm, USB-C on one short edge |
| Sensor | VL53L0X on the purple GY-VL53L0XV2 breakout. Body 12.75 × 16 mm, chip 5.25 × 3.25 mm, facing down |
| Power | USB-C only, out the side of the case |
| Firmware | ESPHome, talking to Home Assistant over the native API |
| Case | One rectangle, 36.6 × 38.7 × 15.06 mm above the lid, with a 10 mm threaded pipe |

The pipe is 25 mm across the crests and has an 18 mm bore. The sensor chip, not the PCB, is centered on that bore. A 32 mm hex nut, 5 mm thick, screws on from under the lid and clamps it. The lid hole is 25.8 mm. The pipe is only 10 mm long, so the lid cannot be thicker than 5 mm or the nut runs out of thread.

![Looking up the pipe at the sensor window](hardware/preview/case-bottom.png)

The window at the can is 6.25 × 4.25 mm and opens at 15°, wider than the 25° field of view, so the pipe wall does not clip it. That was checked on the exported STL: the axis is empty from the pipe tip through the can pocket.

The ESP32 sits on a 1.8 mm ledge along each long edge. The middle of that frame is open, 14.65 mm across, so the sensor (25 × 12.75 mm with its tabs) drops in from the top and a screwdriver reaches both M3 screws. Corner stops at the antenna end take the shove of a USB plug. The cover has one 5 mm leg over the chip. It is 3.61 mm long and reaches 0.35 mm past the chip top, so the cover screws press the module down. It also has 1.35 mm holes, marked B and R, that guide a paperclip onto BOOT and RESET. Each button is centered on one side edge of the USB-C shell, 3 mm behind the shell's inner end. With a 7.35 mm shell and the measured 2 mm overhang, that is 8.35 mm from the PCB's USB edge and 4.47 mm either side of the connector. BOOT is the TX side and RESET is the 5V side, from the besi silkscreen.

![Cover, outer face](hardware/preview/cover-top.png)

![Cover underside, the chip leg toward you](hardware/preview/cover-underside.png)

## Bill of materials

| Qty | Part |
| --- | --- |
| 1 | ESP32-S3 Super Mini, ESP32-S3FH4R2, 4 MB flash, 2 MB quad PSRAM, USB-C. Not the C3, and not an OLED version. |
| 1 | GY-VL53L0XV2 / "VL53L0X V2" purple breakout. Body 12.75 × 16 mm with 3.35 mm mounting holes 20 mm apart. Not a GY-530. |
| 1 | USB-C cable that does data, not charge-only |
| 4 | 60 mm of 28 AWG silicone wire: red, black, blue, yellow |
| 4 | M2.5 × 8 mm self-tapping pan head, for the cover |
| 2 | M3 × 6 mm self-tapping pan head, for the sensor tabs |

Full part notes, the electrical spec, the accuracy caveats, and every dimension with its source are in [docs/specifications.md](docs/specifications.md). A few thicknesses, the USB shell length, and which side of the shell is BOOT are still estimates. They are listed there, and they are parameters in the OpenSCAD file.

## Wiring

![Wiring](hardware/wiring.svg)

| VL53L0X | ESP32-S3 Super Mini | |
| --- | --- | --- |
| VIN | **3V3** | Not the 5V pin |
| GND | **GND** | |
| SDA | **GPIO8** | |
| SCL | **GPIO9** | |
| GPIO1 | leave open | |
| XSHUT | leave open | Pulled up on the chip |

GPIO8 and GPIO9 are the Arduino defaults on this board, and they are not strapping pins. Leave GPIO0 (BOOT), GPIO3, GPIO45, and GPIO46 alone. GPIO19 and GPIO20 are USB D− and D+ and are not on the headers. GPIO48 is the WS2812 and a red LED on the same pin; the firmware exposes it as a light and does not use it as a wire.

Keep the sensor header. Trim the pin tails to 2 mm so they sit in the pocket under that row. 60 mm of wire is enough. More detail and the pin order along each edge: [docs/wiring.md](docs/wiring.md).

```mermaid
flowchart LR
  usb["USB-C 5 V"] --> esp["ESP32-S3 Super Mini"]
  esp -->|"3V3"| vin["VL53L0X VIN"]
  esp -->|"GND"| gnd["VL53L0X GND"]
  esp -->|"GPIO8"| sda["VL53L0X SDA"]
  esp -->|"GPIO9"| scl["VL53L0X SCL"]
```

## Flash

ESPHome 2026.11.2 was used to check this config (`esphome config` reports valid). Any 2025.11 or newer release should load it. The config was not flashed onto hardware here.

```bash
cp firmware/secrets.yaml.example firmware/secrets.yaml
# edit secrets.yaml — the API key in the example is a placeholder
python3 -c "import os,base64; print(base64.b64encode(os.urandom(32)).decode())"

esphome run firmware/cat-hopper.yaml
```

The Super Mini's USB-C port is the ESP32-S3's native USB Serial/JTAG, so logs show up on that cable (`hardware_uart: USB_SERIAL_JTAG`). The board profile is `esp32-s3-devkitc-1` with 4 MB flash, QIO, and quad PSRAM (`qio_qspi`). This chip is an FH4R2: octal PSRAM will not boot it. If a clone never enumerates, change `flash_mode` from `qio` to `dio` and try again. If the port never enumerates on the first attempt, hold BOOT, tap RESET, release BOOT, and run `esphome run` again.

After the first flash, OTA uses the password in `secrets.yaml`. The fallback access point is `cat-hopper-setup` if Wi-Fi does not associate, with the captive portal.

GPIO48 is a light named Status LED, off unless you turn it on. Turning it on also flashes the red LED, because they share the pin.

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
| `light.cat_hopper_status_led` | The GPIO48 WS2812. Off by default |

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
| `hardware/stl/cover.stl` | Outer face on the bed, legs up. |
| `hardware/stl/nut.stl` | Flat, hole vertical. |
| `hardware/stl/test_lid.stl` | Flat. 25.8 mm hole, 3 mm thick. |

![Nut](hardware/preview/nut.png)

The cover is held by four M2.5 × 8 mm self-tapping screws into the corner bosses. It does not snap. If the nut is tight on the pipe, raise `thread_clearance` (default 0.25 mm, nut only). The lid cannot be thicker than 5 mm. Printing detail is in [docs/printing-and-assembly.md](docs/printing-and-assembly.md).

## Assemble

1. Flash the board once, so you know USB works before it is boxed.
2. Peel the film off the VL53L0X. Keep the header. Trim the pin tails to 2 mm.
3. Lower the sensor in from the top, can down, header toward the side the ESP32's 3V3 edge will use. The open middle of the ESP32 frame clears the 25 × 12.75 mm board, the tabs, and the header. Two snaps on the far long edge catch it. Drive the two M3 screws through the tab holes; the opening is clear above both of them. The chip is on the pipe axis. The PCB is not.
4. Solder the four wires. They loop in the open middle between the header and the ESP32 pads.
5. Drop the ESP32 onto the ledge, component side up, USB shell through the side opening. It rests on 1.8 mm of ledge under each long edge. Corner stops 0.25 mm behind the antenna edge take the plug. Screw the cover on with four M2.5 × 8 mm screws. The wide notch is the USB side. The 5 mm leg presses 0.35 mm into the top of the chip. B and R are paperclip guides to BOOT and RESET.
6. Pass the pipe through the test lid, or through a 25.8 mm hole in the hopper lid, and tighten the nut until the lid is clamped against the bottom of the case.

## Calibrate

With the case in the lid you will actually use:

1. Empty hopper, lid closed. Read the distance. Write it into **Empty distance**.
2. Fill it the way you normally fill it. Write that distance into **Full distance**.
3. Fill should sit near 100% when full and near 0% when empty.

A full hopper piles kibble against the end of the pipe. The pipe tip is 12 mm from the window, closer than the ~30 mm where this sensor is trustworthy, so the top of the scale is coarse. The empty end is the measurement the VL53L0X is good at. Kibble is dark and lumpy, the spot is ~90 mm across at 200 mm, and a wall inside the cone will be what you measure instead of the food. More of that, including the datasheet numbers, is in the [specifications](docs/specifications.md).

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

`esphome config firmware/cat-hopper.yaml` is valid on ESPHome 2026.11.2. The STLs are single solids. Rays through the case STL are open from the pipe tip up through the can window, the header pocket keeps a millimetre of floor under the pins, the USB opening is a through-hole, and the sensor envelope (including both tabs and both M3 screws) falls straight through the ESP32 frame onto the floor. OpenSCAD 2021.01 produced the meshes and the PNGs.

Not checked: a printed fit, whether the nut actually turns on your printer, a flash, or a fit of these boards in a printed case. The owner's measurements (both PCB outlines, the tab holes, the can footprint and its offset, the ESP32 thickness, the USB overhang, the chip thickness, the 8 mm leg position, and the buttons relative to the USB shell) are in the model. Still estimated: the sensor PCB thickness, the can height, the height of parts on the back of the sensor, which way the 5.25 × 3.25 can is rotated, the USB shell's 8.94 × 3.26 mm outline and that it sits on the PCB top, the shell's 7.35 mm length, which side of the shell is BOOT, and the button height. Those are called out in the [specifications](docs/specifications.md).
