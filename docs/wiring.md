# Wiring

Four wires. The sensor header stays on the module: its pin tails point down into a 2 mm pocket in the case floor. Trim any tail longer than 2 mm or the board will not sit flat.

![Wiring diagram](../hardware/wiring.svg)

```
USB-C 5 V
    │
    ▼
ESP32-S3 Super Mini (ESP32-S3FH4R2)
    │  3V3  ───────────── VL53L0X VIN
    │  GND  ───────────── VL53L0X GND
    │  GPIO8 (SDA) ────── VL53L0X SDA
    │  GPIO9 (SCL) ────── VL53L0X SCL
    │
    ├── GPIO48  onboard WS2812 and the red LED (same pin)
    ├── GPIO0   BOOT button only (strapping, not on a header)
    ├── GPIO3   strapping, on the TX edge — leave open
    ├── GPIO45, GPIO46  strapping, bottom pads — leave open
    └── GPIO19, GPIO20  USB D− / D+, not broken out

VL53L0X GPIO1   not connected
VL53L0X XSHUT   not connected
```

```mermaid
flowchart LR
  usb["USB-C 5 V"] --> esp["ESP32-S3 Super Mini"]
  esp -->|"3V3"| vin["VL53L0X VIN"]
  esp -->|"GND"| gnd["VL53L0X GND"]
  esp -->|"GPIO8 SDA"| sda["VL53L0X SDA"]
  esp -->|"GPIO9 SCL"| scl["VL53L0X SCL"]
```

## Pin map

Super Mini orientation: component side up, USB-C toward you, antenna at the far end. Your right-hand long edge, from the USB end, is 5V, GND, 3V3, GPIO13, 12, 11, 10, 9, 8. Your left-hand long edge, from the USB end, is TX (GPIO43), RX (GPIO44), GPIO1, 2, 3, 4, 5, 6, 7. Count from the USB end. GPIO0 is the BOOT button and is not on either header.

| VL53L0X | Super Mini | Wire | Why this pin |
| --- | --- | --- | --- |
| VIN | 3V3 | red | Module regulator and the chip both accept 3.3 V. Do not use 5V. |
| GND | GND | black | Next to 3V3, USB end of the same edge. |
| SDA | GPIO8 | blue | Arduino default SDA. Antenna end of the 5V edge. Not a strapping pin. |
| SCL | GPIO9 | yellow | Arduino default SCL. The pin next to GPIO8. |
| GPIO1 | — | — | Interrupt output. Not used. |
| XSHUT | — | — | Leave open. Pulled up on the chip, so it runs. |

GPIO8 and GPIO9 were the wrong I²C pins on the ESP32-C3 Super Mini (strapping and the blue LED). On this S3 board they are ordinary header pins, and they are the Arduino core's default I²C pair. The pins to stay off are different here: GPIO0, GPIO3, GPIO45, and GPIO46 are sampled at reset, and GPIO19/GPIO20 are USB.

All four wires leave the same long edge. 3V3 and GND are the USB end of that edge. GPIO8 and GPIO9 are the antenna end. The case has a slot under the channel lip at each of those two spots so the wires can drop into the gap under the ESP32 and reach the sensor header, which is on the same side of the case.

## Wire length

Cut four 60 mm leads. The boards are a few millimetres apart, and 60 mm leaves a loop so the screwed cover can come off without tugging a pad. 28 AWG silicone tucks through the two slots. There is no reason to go past about 150 mm; 400 kHz I²C on these pull-ups gets marginal on a long floppy lead.

Solder the sensor leads on the top of the header (the face that points up, away from the hopper). The tails already point down into the pocket. Do not add a second row of pins.

## Module pin order

Vendor drawings of the purple module label the header **VIN, GND, SCL, SDA, GPIO1, XSHUT**. A few listings swap the last two names. GPIO1 and XSHUT are both unconnected here, so the swap does not change a wire. Read the silkscreen.

In the case the header edge is the +Y side, the same side as the ESP32's 5V/GND/3V3/GPIO8/GPIO9 edge, so the four wires do not have to cross the chip.
