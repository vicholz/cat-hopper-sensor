# Printing and assembly

Models are OpenSCAD, millimetres, in [`hardware/cat-hopper-case.scad`](../hardware/cat-hopper-case.scad). STLs in `hardware/stl/` match the defaults. Regenerate with `hardware/render.sh` (OpenSCAD 2021 or newer; PNG export needs `--render`, which the script passes).

There is one case. USB-C is on the side. The sensor looks down a threaded pipe, and a hex nut clamps the hopper lid.

| STL | What it is |
| --- | --- |
| `case.stl` | Body, 36.6 × 36.6 × 15.06 mm above the lid, plus a 10 mm pipe. |
| `cover.stl` | Screws on. Four holes, five legs on the inside, two paperclip holes. |
| `nut.stl` | 32 mm across flats, 5 mm thick, matches the pipe thread. |
| `test_lid.stl` | Flat plate with a 25.8 mm hole, 3 mm thick, so the nut can be tried now. |

## Print settings

PETG is the better choice. The sensor snaps flex a little, the threads want some give, and a hopper lid can sit somewhere warm. PLA is fine in a cool, dry room. Skip fibre-filled filament; the snaps and the threads both need a little ductility.

| | |
| --- | --- |
| Nozzle | 0.4 mm |
| Layer height | 0.20 mm. A 2 mm pitch thread prints cleanly at this height; the flank is about 30° off vertical. |
| Perimeters | 4. The pipe wall outside the 18 mm bore is about 2.4 mm at the thread root, so it wants those walls. |
| Infill | 15–20% |
| Supports | None |
| Case | As exported. Pipe tip on the bed, open top up. The first 0.8 mm of the pipe is an unthreaded lead-in so elephant foot does not ruin the first thread. |
| Cover | As exported. Outer face on the bed (counterbores down), legs and guide tubes up. |
| Nut | Flat, hole vertical. |
| Test lid | Flat. |

`tol = 0.30` mm is extra room in the ESP32 channel (0.15 mm a side). It does not change the thread. If the nut is tight, raise `thread_clearance` (default 0.25 mm, applied to the nut only; the pipe crests stay 25 mm). If the pipe will not pass the lid hole, raise `lid_hole_clearance` (default 0.8 mm, so the hole is 25.8 mm).

The sensor snaps hook 0.70 mm back over the PCB, with a 0.34 mm gap, sized for a 1.6 mm board. That thickness was not remeasured. A thinner board still catches; the hold is just looser. The ESP32 is not snapped. It drops into a channel.

## Screws

| | |
| --- | --- |
| Cover | Four M2.5 × 8 mm self-tapping pan heads. Boss pilot 2.05 mm, 7 mm deep, boss 6.4 mm across. Cover hole 2.8 mm, counterbore 5.2 mm × 2.2 mm. |
| Sensor | Two M3 × 6 mm self-tapping pan heads, through the 3.35 mm tab holes into 2.50 mm pilots. The pilots start 1 mm above the lid face so they do not break into the bore. |

The cover lip is a locator, 1.4 mm tall. It does not snap. The screws are what hold it. A notch on the USB side is wider than the shell so the lip does not land on the connector, and so the cover only fits one way.

## The lid

The pipe is always 10 mm. The nut is 5 mm and needs that full 5 mm of thread past the lid, so the lid cannot be thicker than 5 mm. Thinner is fine: the nut simply screws further up until it clamps. Default test plate is 3 mm.

Parameters, all at the top of the OpenSCAD file:

| Parameter | Default | |
| --- | --- | --- |
| `pipe_od` | 25 | Crest diameter, mm |
| `pipe_len` | 10 | How far the pipe sticks out, mm |
| `pipe_bore` | 18 | Clear hole the sensor looks through. OpenSCAD refuses to render if this clips the field-of-view cone |
| `thread_pitch` | 2 | mm |
| `thread_clearance` | 0.25 | Radial, nut only |
| `lid_hole_clearance` | 0.8 | Added to `pipe_od` for the lid hole |
| `nut_thick` | 5 | mm |
| `nut_af` | 32 | Across flats, mm |
| `lid_thickness` | 3 | Test plate only. Keep it ≤ 5 |
| `tol` | 0.30 | ESP32 channel, total |
| `use_sensor_screws` | true | `false` omits the M3 pilots |
| `header_relief_d` | 2 | Pocket depth under the sensor header |
| `chip_long_along_x` | true | Set `false` if the 5.25 mm side of the can runs across the board |
| `usb_extra` | 0.50 | Added to the 8.94 × 3.26 mm shell for the stadium opening |
| `usb_proud` | 0.15 | How far the shell face sits outside the outer wall |
| `esp_rear_gap` | 0.25 | Air between the antenna edge and the channel back wall |
| `chip_leg_gap` | 0.15 | Air between the 5 mm leg and the top of the ESP32 chip. `0` is light contact |
| `cover_press_gap` | 0.20 | Air between the four smaller legs and the PCB |
| `boot_from_usb`, `boot_y`, `rst_from_usb`, `rst_y` | 8.4, −4.15, 8.4, 3.85 | Button centers. Estimates. See specifications |

## Assembly

1. Flash the Super Mini once over USB, or flash it in the case; the opening is on the side. OTA works after that.
2. Peel the film off the VL53L0X. Leave the header on. Trim pin tails to 2 mm or shorter.
3. Solder four 60 mm wires to VIN, GND, SDA, and SCL. GPIO1 and XSHUT stay open.
4. Set the sensor in, can down, header toward the side that will also hold the ESP32's 3V3 edge. The two snaps on the opposite long edge hold it while the M3 screws go into the tab holes. The chip, not the PCB, sits on the pipe axis.
5. Drop the ESP32 in from above, component side up, USB shell through the side opening, antenna toward the back wall. The channel is open at the USB end. The back wall is 0.25 mm behind the antenna edge and stops the board when a cable is pushed in. The lips on the long edges are only as tall as the 1.2 mm PCB.
6. Tuck the wires. 3V3 and GND leave the USB end of the 5V edge and run along the lip to the slot inboard of the cover boss. GPIO8 and GPIO9 drop through the slot at the antenna end of that same edge. Both slots open into the gap under the ESP32 floor, on the header side of the sensor.
7. Set the cover on (the wide notch is the USB side) and drive the four M2.5 screws. The 5 mm leg stops 0.15 mm above the ESP32 chip. The four smaller legs stop 0.20 mm above the PCB. A paperclip in B reaches BOOT and R reaches RESET. Those positions are estimates; shift `boot_from_usb`, `boot_y`, `rst_from_usb`, and `rst_y` if a clip misses.
8. Pass the pipe through the test lid, or through a 25.8 mm hole in the hopper lid, and run the nut up until the lid is clamped against the flat bottom of the case.

The antenna has 1.8 mm of plastic over it. That is fine for an access point in the same room. Do not line the case with foil.

## What was not test-fit

The STLs are single solids. Rays through the exported case are open on the pipe axis from the tip up through the 6.25 × 4.25 mm window, the header pocket is 2 mm deep and still has floor under it, the USB opening is a through-hole, the channel back wall is solid at the antenna edge, and the M3 pilots stop above the bore. The cover mesh has the 5 mm leg, the four smaller legs, and the two 1.35 mm holes. Nothing here has been printed. Button centers are taken from a KiCad silkscreen, about ±1 mm, and the button height is a guess. Thread fit and button aim are the two things to check on the first print.
