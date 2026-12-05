# Wiring

Four wires. No headers. The sensor is powered from 3.3 V, not from the 5 V pin.

![Wiring diagram](../hardware/wiring.svg)

```
USB-C 5 V
    │
    ▼
ESP32-C3 Super Mini
    │  3V3  ───────────── VL53L0X VIN
    │  GND  ───────────── VL53L0X GND
    │  GPIO6 (SDA) ────── VL53L0X SDA
    │  GPIO7 (SCL) ────── VL53L0X SCL
    │
    ├── GPIO8  onboard blue LED only (active low, strapping pin)
    └── GPIO9  BOOT button only (strapping pin)

VL53L0X GPIO1   not connected
VL53L0X XSHUT   not connected
```

```mermaid
flowchart LR
  usb["USB-C 5 V"] --> esp["ESP32-C3 Super Mini"]
  esp -->|"3V3"| vin["VL53L0X VIN"]
  esp -->|"GND"| gnd["VL53L0X GND"]
  esp -->|"GPIO6 SDA"| sda["VL53L0X SDA"]
  esp -->|"GPIO7 SCL"| scl["VL53L0X SCL"]
```

## Pin map

Super Mini orientation: component side up, USB-C toward you, antenna at the far end. The left header, from the USB end upward, is GPIO5, 6, 7, 8, 9, 10, 20, 21. The right header, from the USB end upward, is 5V, GND, 3V3, GPIO4, 3, 2, 1, 0. Many boards only silk-screen 5V, G, 3.3, 0, and 21 on the top; the other numbers are on the back. Count from the USB end rather than trusting a faded digit.

| VL53L0X | Super Mini | Wire | Why this pin |
| --- | --- | --- | --- |
| VIN | 3V3 | red | Module regulator and the chip both accept 3.3 V. Do not use 5V. |
| GND | G / GND | black | |
| SDA | GPIO6 | blue | Not a strapping pin. On the same edge as SCL, near the USB end. |
| SCL | GPIO7 | yellow | Same. |
| GPIO1 | — | — | Interrupt output. Not used. |
| XSHUT | — | — | Leave open. Pulled up on the chip, so it runs. |

GPIO6 and GPIO7 were chosen because the Arduino core's default I²C pins on this board are GPIO8 and GPIO9, and those are the wrong pins here: GPIO8 is the LED and a strapping pin, GPIO9 is the BOOT strapping pin. Using them as I²C makes the LED chatter and can hold the chip in the download bootloader.

## Wire length

Cut four 60 mm leads. All three cases keep the boards within about 40 mm of each other, and 60 mm leaves a small loop so the cover can come off without tugging a pad. 28 AWG silicone is easy to tuck into the wire channel. There is no reason to go past about 150 mm; 400 kHz I²C on these pull-ups gets marginal on a long floppy lead, and nothing in this case needs it.

Solder the sensor leads on the back of the module (the side that faces up, away from the hopper) and trim every tail flush on the sensor face. A tail sticking down lands in the aperture. Do not install the 6-pin header. It is meant to point out of the sensor face, which is the face that sits against the aperture floor.

## Module pin order

Vendor drawings of the purple module label the header **VIN, GND, SCL, SDA, GPIO1, XSHUT**, sensor side up, header along the bottom. A few listings swap the last two names. GPIO1 and XSHUT are both unconnected here, so the swap does not change a wire. Read the silkscreen. If a board has no legend, it is not worth guessing: only VIN, GND, SCL, and SDA are used, and those four are stable across the listings checked for this repo.
