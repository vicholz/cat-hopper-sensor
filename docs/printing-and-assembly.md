# Printing and assembly

Models are OpenSCAD, millimetres, in [`hardware/cat-hopper-case.scad`](../hardware/cat-hopper-case.scad). STLs in `hardware/stl/` match the defaults. Regenerate with `hardware/render.sh` (OpenSCAD 2021 or newer; PNG export needs `--render`, which the script passes).

There is one case. USB-C is on the side. The sensor looks down a threaded pipe, and a hex nut clamps the hopper lid.

| STL | What it is |
| --- | --- |
| `case.stl` | Body, 39.6 × 33.6 × 15.7 mm above the lid, plus a 10 mm pipe. |
| `cover.stl` | Screws on. Four holes, no snaps. |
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
| Cover | As exported. Outer face on the bed (counterbores down), lip up. |
| Nut | Flat, hole vertical. |
| Test lid | Flat. |

`tol = 0.30` mm is extra room in the board pockets. It does not change the thread. If the nut is tight, raise `thread_clearance` (default 0.25 mm, applied to the nut only; the pipe crests stay 25 mm). If the pipe will not pass the lid hole, raise `lid_hole_clearance` (default 0.8 mm, so the hole is 25.8 mm).

Board snaps hook 0.70 mm back over the PCB, with a 0.34 mm gap and a 45° lead-in, sized for a 1.6 mm board. A thinner Super Mini still catches; the hold is just looser.

## Screws

| | |
| --- | --- |
| Cover | Four M2.5 × 8 mm self-tapping pan heads. Boss pilot 2.05 mm, 7 mm deep, boss 6.4 mm across. Cover hole 2.8 mm, counterbore 5.2 mm × 2.2 mm. |
| Sensor, optional | M2 × 6 mm pan head into a 1.65 mm pilot, only if it lines up with the module hole. |

The cover lip is a locator, 1.4 mm tall. It does not snap. The screws are what hold it.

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
| `tol` | 0.30 | Board pockets |
| `use_sensor_screws` | true | `false` omits the M2 pilots |
| `sensor_hole_pitch` | 20 | If you measure the real holes |
| `sensor_chip_dx`, `sensor_chip_dy` | 0 | Shift the aperture if the can is off-center |
| `usb_extra` | 0.50 | Added to the 8.94 × 3.26 mm shell for the stadium opening |
| `usb_lip` | 0.85 | Wall left in front of the connector |

## Assembly

1. Flash the Super Mini once over USB, or flash it in the case; the opening is on the side. OTA works after that.
2. Peel the film off the VL53L0X.
3. Solder four 60 mm wires. No pin headers. Flush-cut the leads on the sensor face so they do not enter the hole.
4. Snap the sensor in, can down, over the rectangular window. Add M2 screws if they find the pilots.
5. Snap the ESP32 in above it, USB connector in the side opening, component side up, antenna toward the opposite wall. Drop it straight down; the ramps on the rear stops nudge it toward the USB opening, and once it is seated those stops are 0.25 mm behind the antenna edge. The shelves and the stops are outside the sensor. The stops meet the short edge inboard of the side pins, and they stay below the antenna on the top face.
6. Tuck the wires into the gap under the ESP32. That gap is open at the USB end, which is where 3V3, GND, GPIO6, and GPIO7 all are. The rear stops are at the other end.
7. Set the cover on (the notch, and the B/R holes, mark the USB side) and drive the four M2.5 screws. A paperclip in B reaches BOOT and R reaches RESET. The tubes stop 0.8 mm short of the buttons. Those positions are estimates from photos; shift `boot_from_usb`, `boot_y`, `rst_from_usb`, and `rst_y` if a clip misses. See the specifications.
8. Pass the pipe through the test lid, or through a 25.8 mm hole in the hopper lid, and run the nut up until the lid is clamped against the flat bottom of the case.

The antenna has 1.8 mm of plastic over it. That is fine for an access point in the same room. Do not line the case with foil.

## What was not test-fit

The STLs are single solids. A ray through the exported case is open on the pipe axis from the tip up through the can window, the USB opening is a through-hole, both rear stops are solid, and the sensor column and the USB-end wire gap are empty. Nothing here has been printed, and no physical board was measured. Button centers are photo estimates, about ±1.5 mm. Thread fit and button aim are the two things to check on the first print; `thread_clearance` and the `boot_*` / `rst_*` parameters are the knobs.
