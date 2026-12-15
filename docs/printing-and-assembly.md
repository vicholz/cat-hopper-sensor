# Printing and assembly

Models are OpenSCAD, millimetres, in [`hardware/cat-hopper-case.scad`](../hardware/cat-hopper-case.scad). STLs in `hardware/stl/` match the defaults. Regenerate with `hardware/render.sh` (OpenSCAD 2021 or newer; PNG export needs `--render`, which the script passes).

There is one case. USB-C is on the side. The sensor looks down a threaded pipe, and a hex nut clamps the hopper lid.

| STL | What it is |
| --- | --- |
| `case.stl` | Body, 36.6 × 38.7 × 15.06 mm above the lid, plus a 10 mm pipe. |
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

The sensor snaps hook 0.70 mm back over the PCB, with a 0.34 mm gap, sized for a 1.6 mm board. That thickness was not remeasured. A thinner board still catches; the hold is just looser. The ESP32 is not snapped. It sits on a ledge. The ledge overhangs 1.8 mm and has a 45° chamfer underneath, so it prints without supports with the pipe on the bed.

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
| `tol` | 0.30 | Gap between the ESP32 edge and the locating wall, total |
| `use_sensor_screws` | true | `false` omits the M3 pilots |
| `header_relief_d` | 2 | Pocket depth under the sensor header |
| `chip_long_along_x` | true | Set `false` if the 5.25 mm side of the can runs across the board |
| `usb_extra` | 0.50 | Added to the 8.94 × 3.26 mm shell for the stadium opening |
| `usb_proud` | 0.15 | How far the shell face sits outside the outer wall |
| `esp_rear_gap` | 0.25 | Air between the antenna edge and the corner stops |
| `esp_lip` | 1.8 | Width of the ledge under each long edge of the ESP32 |
| `chip_leg_gap` | 0.15 | Air between the 5 mm leg and the top of the ESP32 chip. `0` is light contact |
| `cover_press_gap` | 0.20 | Air between the four smaller legs and the PCB |
| `usb_shell_len` | 7.35 | Assumed USB-C shell length. On-board depth is this minus the 2 mm overhang |
| `button_behind_shell` | 3 | Measured: button centers behind the inner end of the shell |
| `boot_from_usb`, `boot_y`, `rst_from_usb`, `rst_y` | 8.35, −4.47, 8.35, 4.47 | Derived. Y is from the ESP32 centerline. See specifications |

## Assembly

1. Flash the Super Mini once over USB, or flash it in the case; the opening is on the side. OTA works after that.
2. Peel the film off the VL53L0X. Leave the header on. Trim pin tails to 2 mm or shorter.
3. Lower the sensor in from the top, can down, header toward +Y (the side the ESP32's 3V3 edge will use). The frame opening is 14.65 mm across, from y = −5.2 mm to y = 9.45 mm, and it is open in X from the USB wall to the far wall. That clears the 25 × 12.75 mm board with about 0.95 mm a side, the tabs, and the header. The two snaps on the −Y edge catch the board. They sit under the chamfer of the ledge and still flex.
4. Drive the two M3 screws. Both holes (x = ±10 mm, y = 2.125 mm) are in the open middle, so a screwdriver comes straight down.
5. Solder the four 60 mm wires to VIN, GND, SDA, and SCL. GPIO1 and XSHUT stay open. The loop lives in the open middle, from the header up to where the ESP32 pads will be.
6. Drop the ESP32 onto the ledge, component side up, USB shell through the side opening, and solder the other end of each wire if it is not already on the pads. Each long edge rests on 1.8 mm of ledge (castellations included). A wall 1.1 mm thick and 1.2 mm tall stands just outside each long edge. Two stops at the antenna corners, 0.25 mm behind the PCB, take the plug. They do not cross the opening, because the sensor's tabs reach past the antenna end of the ESP32.
7. Set the cover on (the wide notch is the USB side) and drive the four M2.5 screws. The 5 mm leg stops 0.15 mm above the ESP32 chip. The four smaller legs stop 0.20 mm above the PCB. A paperclip in B reaches BOOT and R reaches RESET. The holes are 8.35 mm from the USB edge of the PCB and 4.47 mm either side of the connector. If a clip misses, change `usb_shell_len` or `button_behind_shell`.
8. Pass the pipe through the test lid, or through a 25.8 mm hole in the hopper lid, and run the nut up until the lid is clamped against the flat bottom of the case.

The antenna has 1.8 mm of plastic over it. That is fine for an access point in the same room. Do not line the case with foil.

## What was not test-fit

The STLs are single solids. Rays through the exported case are open on the pipe axis from the tip up through the 6.25 × 4.25 mm window, the header pocket is 2 mm deep and still has floor under it, the USB opening is a through-hole, and a downward ray through every corner of the 25 × 12.75 mm sensor and through both M3 screws hits the floor rather than the ledge. The ledge top is at 9.6 mm and its underside is a 45° chamfer. The cover mesh has the 5 mm leg, the four smaller legs, and the two 1.35 mm holes. Nothing here has been printed. The button holes follow the measured 3 mm offset and the shell's side edges; the 7.35 mm shell length and which side is BOOT are the remaining guesses, along with the button height. Thread fit and button aim are the two things to check on the first print.
