# Printing and assembly

Models are OpenSCAD, millimetres, in [`hardware/cat-hopper-case.scad`](../hardware/cat-hopper-case.scad). STLs in `hardware/stl/` match the defaults. Regenerate with `hardware/render.sh` (OpenSCAD 2021 or newer; PNG export needs `--render`, which the script passes).

## Which case

| STL | When to print it |
| --- | --- |
| `case_a.stl` + `cover_a.stl` | USB cable leaves the side. ESP32 lies flat above the sensor. Smallest of the tall options: 35.6 × 27.6 × 16.6 mm above the lid. |
| `case_b.stl` + `cover_b.stl` | USB cable leaves the top, through the cover. ESP32 stands on its antenna end. 35.6 × 25.9 × 26.8 mm above the lid. Use this when the hopper sits against a wall and the side is blocked. |
| `case_c.stl` + `cover_c.stl` | USB leaves the side, and there is almost no headroom. Boards are side by side. 35.6 × 40.3 × 10.2 mm above the lid. |
| `test_lid.stl` | A 90 mm plate with the default lid hole, so the plug can be test-fit now. |

Print a cover that matches the case. The letter on the cover (A, B, C) is the variant.

Snap arms stick out about 3.4 mm past the body on three sides. The body sizes above do not include them, and they do not include the snout. The snout passes through the lid and sticks 3.2 mm past the underside with the default parameters.

## When the hopper lid is known

Edit the block at the top of the OpenSCAD file and re-export **the case and the test lid**. Nothing else in the file needs to change for a different lid.

| Parameter | Default | Change it to |
| --- | --- | --- |
| `lid_hole_shape` | `"round"` | `"rect"` if the hole is rectangular |
| `lid_hole_d` | `18` | The round hole's diameter, mm |
| `lid_hole_x`, `lid_hole_y` | `28`, `16` | The rectangular hole, mm |
| `lid_thickness` | `3` | Measured thickness of the lid, mm |
| `plug_protrusion` | `3.2` | How far the snout should stick into the hopper, mm |
| `tol` | `0.30` | Up by 0.05–0.10 if your printer runs fat and the plug will not enter |

OpenSCAD refuses to render if the flared aperture no longer fits inside the plug (thick lid, long snout, small hole). The error tells you which parameter to grow. With an 18 mm hole the default cone fits up to about a 6 mm lid.

Other parameters worth knowing, not lid-related:

| Parameter | Default | |
| --- | --- | --- |
| `use_sensor_screws` | `true` | `false` omits the M2 pilots |
| `sensor_hole_pitch` | `20` | Centre distance of the two sensor holes, if you measure it |
| `sensor_chip_dx`, `sensor_chip_dy` | `0` | Move the aperture if the can is not in the middle of the PCB |

## Material, orientation, clearance

PETG is the better choice. The snap tongues and the cover arms flex, and a hopper lid gets warm if it sits over a sunny spot or a heating vent. PLA prints the same geometry and is fine in a cool, dry room. Do not use a fibre-filled filament for the arms; they need to bend.

| | |
| --- | --- |
| Nozzle | 0.4 mm |
| Layer height | 0.20 mm |
| Perimeters | 4 |
| Infill | 15–20% |
| Supports | None |
| Case orientation | As exported. The snout tip is the bottom of the STL, so it sits on the bed and the open top faces up. |
| Cover orientation | As exported. Plate on the bed, lip upward. |
| Test lid | Flat. |

The snout tip has a 0.45 mm chamfer so a fat first layer does not grow the plug past the hole. If the plug still will not start, trim that chamfer with a knife before you change `tol`.

`tol = 0.30` mm is the clearance used everywhere a part has to pass another part: it is added to each board pocket, and it is subtracted from the plug relative to the lid hole (0.30 mm on the diameter for a round hole, 0.30 mm per axis for a rectangular one). Cover-lip clearance is a separate 0.15 mm per side. The cover arms overlap the lip by about 0.6 mm, which is the snap.

Board snaps hook 0.70 mm back over the PCB, with a 0.34 mm gap beside the edge and a 45° lead-in. Designed around a 1.6 mm PCB. If your Super Mini measures thinner, the hook still catches; it will just be a looser hold.

## Retention: snaps and screws

The sensor is held by a snap at each short end of the PCB. Those snaps land on the outline, which is the dimension the sellers publish (25 × 10.7 mm). The ESP32 is held the same way, on its long edges and on the antenna end, clear of the USB connector.

M2 pilots (1.65 mm, about 2.5 mm deep) are also in the floor under the sensor holes, 20 mm apart. That 20 mm figure is an interpretation of a one-line vendor spec, not a drawing, so the screws are optional on purpose:

- If an M2 screw drops through the module hole into the pilot, use it. An M2 × 6 mm pan head from the top clamps the board and stops the aim from shifting. This is the better hold when the pitch is right.
- If the screw misses, the board still sits on the snaps. Measure the real centre distance, set `sensor_hole_pitch`, reprint, or leave the screws out.

Do not switch to screws only. A wrong pitch would then be the thing holding the optical axis.

## Assembly

1. Flash the Super Mini once over USB before it goes in the case, or leave the USB opening reachable and flash it in place. See the README for the ESPHome commands. OTA works after the first flash.
2. Peel the protective film off the VL53L0X window.
3. Solder four 60 mm wires. No pin headers on either board. Trim the sensor-side leads flush.
4. Drop the sensor in, can down, over the aperture. The two end snaps click over the short edges. Add M2 screws if the holes line up.
5. Variant A or C: drop the ESP32 in with the USB connector in the side opening, antenna toward the opposite wall, component side up. The side snaps click over the long edges.
6. Variant B: slide the ESP32 down into the cradle, antenna end down, component side toward the tall empty side of the slot (away from the sensor), USB up. The cover's rectangular hole locates the connector.
7. Tuck the wires into the gap between the boards. On A that gap is the 2.6 mm space under the ESP32, open at the USB end where both the I²C pins and the power pins live. On C it is the groove between the boards. On B the USB-end pins are above the cradle and stay reachable.
8. Snap the cover on. The lip gaps are the USB side and a fingernail pry notch. The pry notch is offset from the snap arm so the arm still has lip to catch.
9. Snap the plug into the test lid, then into the hopper lid once that hole matches the parameters.

The ceramic antenna sits against plastic, 1.8 mm of wall. That is fine for a hopper in the same room as the access point. Do not line the case with foil or copper tape.

## What was not test-fit

These STLs were rendered and checked as meshes (one solid each, aperture open, cradle slot empty, screw pilots present). They have not been printed, and no physical Super Mini or VL53L0X was measured for this repo. The first print should be the test lid plus one case, checked with the actual boards before printing a second variant. The parameters above are the knobs if something is tight.
