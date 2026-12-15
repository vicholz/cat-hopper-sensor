// Cat hopper level sensor — one printed case.
// CC0 1.0. The thread sweep below is original, not copied from a threaded-rod library.
//
// Parts (openscad -D 'part="case"' -o case.stl thisfile.scad):
//   case       body, side USB-C, sensor at the bottom, threaded pipe
//   cover      screws on with four M2.5 self-tappers; legs hold the ESP32 down
//   nut        5 mm hex nut for the pipe
//   test_lid   flat plate with the lid hole
//   section    case cut on Y=0, through the chip and the pipe
//
// Print the case pipe-down, the cover outer-face down, the nut and the
// test lid flat. No supports.
//
// Board numbers are the owner's measurements unless the comment says estimate.
// Tab outline, which way the 5.25×3.25 chip is rotated, button centers, and
// the unmeasured thicknesses are spelled out in docs/specifications.md.

/* [Clearance] */
tol = 0.30; // [0.1:0.05:0.8]

/* [Pipe and thread] */
pipe_od = 25;          // external crest diameter, mm
pipe_len = 10;         // protrusion below the case bottom, mm
pipe_bore = 18;        // clear bore the sensor looks through, mm
thread_pitch = 2.0;    // [1:0.25:3]
// Radial gap added to the NUT only, so the 25 mm crests still measure 25 mm
// and the printed nut is the loose part. Raise this if the nut is tight.
thread_clearance = 0.25; // [0.1:0.05:0.6]
// Extra diameter of the hole in the lid, beyond pipe_od, so the crests pass through.
lid_hole_clearance = 0.8; // [0.3:0.1:2]
nut_thick = 5;
nut_af = 32;           // across flats, mm
// How many straight segments per turn. 32 is a decent thread; 48 is smoother and slower.
thread_slices = 32;

/* [Lid test plate] */
// The pipe is 10 mm and the nut is 5 mm, so a fully engaged nut leaves
// 5 mm for the lid. Thicker than that and the nut runs out of thread.
lid_thickness = 3.0; // [1:0.5:5]

/* [Cover screws — M2.5 self-tapping] */
screw_pilot = 2.05;    // hole in the boss
screw_clear = 2.80;    // hole in the cover
screw_head_d = 5.2;    // counterbore for an M2.5 pan head
screw_head_h = 2.2;
boss_od = 6.4;

/* [VL53L0X — measured] */
// PCB body, not including the mounting tabs. The 16 mm axis runs X (between
// the short ends). The 12.75 mm axis runs Y (the short ends themselves).
sens_body_l = 16.0;
sens_body_w = 12.75;
sens_t = 1.60;             // ESTIMATE. Not remeasured. Standard FR4.
sens_chip_h = 1.00;        // ESTIMATE. Datasheet can height; the footprint was measured, the height was not.
sens_back = 2.00;          // ESTIMATE. Keepout above the PCB for parts other than the screw heads.
// Tabs: 5 mm wide (across Y), on the two short ends, each a rounded end
// whose diameter equals that 5 mm width. Hole centers are 20 mm apart, so
// each hole is 2 mm past the 16 mm body. The round end is a 2.5 mm radius
// circle on the hole, and the tab sticks out 4.5 mm. Overall length 25 mm.
// The neck between the hole and the body, along the centerline, is
// 2.0 − 3.35/2 = 0.325 mm. That is the board, not a printed wall.
sens_tab_w = 5.0;
sens_hole_d = 3.35;
sens_hole_pitch = 20.0;
// Chip footprint. Long side along the board's long axis (X). That orientation
// is an interpretation: the measurement gives 5.25×3.25 and does not say
// which way the rectangle lies. Set chip_long_along_x = false to swap it.
sens_chip_l = 5.25;
sens_chip_w = 3.25;
chip_long_along_x = true;
// Chip center is 8.5 mm from the header long edge, and 8 mm from a short
// side. The body is 16 mm between the short sides, so 8 mm from one short
// side is the center. The board is shifted in Y until this chip, not the
// PCB, sits on the pipe axis.
sens_chip_from_header = 8.5;
// Header pin tails. Pocket under the header row.
header_relief_d = 2.0;
header_relief_w = 3.4;     // how far the pocket reaches in from the header edge
header_relief_l = 14.0;    // 6 pins at 2.54 mm is 12.7 mm; this covers that row
// M3 self-tapping pilot in the floor under each 3.35 mm tab hole.
m3_pilot = 2.50;
use_sensor_screws = true;

/* [ESP32-S3 Super Mini — measured] */
esp_l = 23.50;
esp_w = 18.25;
esp_t = 1.20;
esp_comp = 1.00;           // module / chip thickness on the top face, measured
// USB-C shell past the PCB edge, measured. The shell's 8.94×3.26 mm outline
// is still the Type-C receptacle, not a new measurement.
usb_overhang = 2.0;
// How far the shell face sits outside the outer wall once the board is back
// against the channel. Positive is proud of the case.
usb_proud = 0.15;

/* [USB-C receptacle] */
usb_shell_w = 8.94;
usb_shell_h = 3.26;
usb_extra = 0.50;          // added to both opening dimensions
usb_lip = 0.85;            // outer lead-in depth

/* [Optics] */
// 0.50 mm of clearance on every side of the measured 5.25×3.25 footprint.
aperture_margin = 0.50;
cone_half = 15;            // 12.5 deg FoV half-angle plus 2.5 deg
air_gap = 0.30;

/* [ESP32 channel] */
// Air behind the antenna edge before the rear stop. The USB end is open,
// and so is the middle: the board sits on a lip, not on a floor.
esp_rear_gap = 0.25; // [0:0.05:1.5]
wire_gap = 3.00;           // air between the sensor parts and the underside of the lip
// How much of the ESP32 PCB rests on the ledge. The board is 2.75 mm wider
// than the sensor on each side; 1.8 mm of that is the ledge, and the rest is
// the gap the sensor drops through. Castellations may sit on the ledge.
esp_lip = 1.80; // [1.2:0.1:2.4]
// 5 mm leg on the chip. Its center is 8 mm from the antenna edge (the end
// opposite USB) and on the board centerline. Negative gap is a press into
// the chip: -0.35 mm means the leg is 0.35 mm past the chip top, so the
// cover screws clamp the module down. It was 0.15 mm of air, then lengthened
// 0.5 mm.
chip_leg_d = 5.0;
chip_leg_from_rear = 8.0;
chip_leg_gap = -0.35; // [-1:0.05:1]

/* [BOOT / RESET paperclip guides] */
clip_d = 1.35; // [1.0:0.05:2.0]
button_gap = 0.80; // [0.3:0.1:2]
// ESTIMATE. Actuator height is not on the footprint. A short SMD tact is
// usually under 2.5 mm; the tube stays this far above the PCB plus button_gap,
// and a shorter button is still reached by the paperclip.
button_h = 2.40; // [1:0.1:4]
// Measured: one button on each side of the USB-C shell, centered on that
// side's edge, about 3 mm behind the shell's inner end.
// The shell is 8.94 mm wide, so those edges are ±4.47 mm from the connector
// center (the ESP32 centerline). The shell sticks out 2 mm (usb_overhang).
// Its length along the board was not measured. A Type-C receptacle with this
// 8.94 × 3.26 mm shell is commonly 7.35 mm long, inside the 7.3–7.5 mm range
// for these parts. On-board depth = 7.35 − 2.00 = 5.35 mm, so the buttons
// are 8.35 mm from the PCB's USB edge. A 7.50 mm shell would move them
// 0.15 mm toward the antenna.
// Which side is BOOT is still the besi silkscreen, not a new measurement:
// BOOT on the TX edge (−Y), RESET on the 5V edge (+Y).
usb_shell_len = 7.35; // [7.3:0.05:7.5]
button_behind_shell = 3.0; // [1:0.1:6]
boot_from_usb = usb_shell_len - usb_overhang + button_behind_shell;
boot_y = -usb_shell_w / 2;
rst_from_usb = boot_from_usb;
rst_y = usb_shell_w / 2;

/* [Part] */
part = "case"; // [case, cover, nut, test_lid, section]

/* [Hidden] */
wall = 1.80;
seat_z = 3.00;                         // sensor PCB, hopper face, above the lid face
corner_r = 2.2;
cover_t = 2.60;
lip_h = 1.40;
lip_t = 1.30;
lip_gap = 0.25;
ch_wall = 1.10;                        // locating lip above the ledge, PCB-tall
plate_t = 1.40;                        // thickness of the flat part of the ledge

// Cavity. Origin is the pipe axis, which is the VL53L0X chip, not the PCB.
// +Y is taller because the ESP32 is shifted that way (see esp_cy) and the
// cover bosses have to clear its edge.
ix0 = -18; ix1 = 15;
iy0 = -16.5; iy1 = 18.6;
boss_y_neg = -12.8;
boss_y_pos = 14.85;
boss_x_usb = -14.2;
boss_x_ant = 11.2;

function aperture_x() = (chip_long_along_x ? sens_chip_l : sens_chip_w) + 2 * aperture_margin;
function aperture_y() = (chip_long_along_x ? sens_chip_w : sens_chip_l) + 2 * aperture_margin;
// Chip local Y from the body center. Header edge is the +Y side of the body.
function sens_chip_local_y() = sens_body_w / 2 - sens_chip_from_header;
// Shift the body so the chip lands on the axis.
function sens_cy() = -sens_chip_local_y();
function sens_cx() = 0;
function tab_r() = sens_tab_w / 2;
function tab_protrusion() = (sens_hole_pitch - sens_body_l) / 2 + tab_r();
function sens_overall_l() = sens_body_l + 2 * tab_protrusion();

// Shell face sits usb_proud outside the outer wall. The PCB edge is one
// measured overhang back from that face.
function esp_x0() = (ix0 - wall) - usb_proud + usb_overhang;
function esp_rear_x() = esp_x0() + esp_l;
function esp_stop_x() = esp_rear_x() + esp_rear_gap;
function esp_seat() = seat_z + sens_t + sens_back + wire_gap;
// Same Y as the sensor body. Each long edge of the ESP32 then hangs
// (esp_w - sens_body_w) / 2 = 2.75 mm past the sensor, which is where the
// ledge sits. The USB opening moves with this shift.
function esp_cy() = sens_cy();
function esp_edge(s) = esp_cy() + s * esp_w / 2;
// Inner edge of the ledge. s = +1 is the +Y rail, s = -1 the -Y rail.
function lip_inner(s) = esp_edge(s) - s * esp_lip;
function body_h() = esp_seat() + esp_t + usb_shell_h + 1.0;
function usb_zc() = esp_seat() + esp_t + usb_shell_h / 2;
function chip_leg_x() = esp_rear_x() - chip_leg_from_rear;
function boss_y(s) = s > 0 ? boss_y_pos : boss_y_neg;

function pipe_r_major() = pipe_od / 2;
function thread_depth() = (5/8) * thread_pitch * sqrt(3) / 2;
function pipe_r_minor() = pipe_r_major() - thread_depth();
function lid_hole_d() = pipe_od + lid_hole_clearance;
function max_lid() = pipe_len - nut_thick;

module report() {
  z_face = seat_z - sens_chip_h;
  z_cone = z_face - air_gap;
  path = z_cone - (-pipe_len);
  grow = path * tan(cone_half);
  ex = aperture_x() + 2 * grow;
  ey = aperture_y() + 2 * grow;
  need_r = sqrt(pow(ex / 2, 2) + pow(ey / 2, 2));
  usb_w = usb_shell_w + usb_extra;
  usb_h = usb_shell_h + usb_extra;
  hole_r = sqrt(pow(sens_hole_pitch / 2, 2) + pow(sens_cy(), 2));
  echo("=== cat hopper case ===");
  echo(str("body outer ", (ix1 - ix0) + 2 * wall, " x ", (iy1 - iy0) + 2 * wall,
           " x ", body_h(), " mm above the lid, pipe ", pipe_len, " mm below"));
  echo(str("sensor body ", sens_body_l, " x ", sens_body_w,
           " overall with tabs ", sens_overall_l(),
           " tab protrusion ", tab_protrusion(),
           " board center y ", sens_cy()));
  echo(str("chip on axis, aperture ", aperture_x(), " x ", aperture_y(),
           " (package ", sens_chip_l, " x ", sens_chip_w, " plus ", aperture_margin, " a side)"));
  echo(str("thread major ", pipe_od, " mm, pitch ", thread_pitch,
           " mm, depth ", thread_depth(), " mm, root dia ", 2 * pipe_r_minor()));
  echo(str("bore ", pipe_bore, " mm; cone circumradius at the pipe end ", need_r));
  echo(str("nut ", nut_af, " mm across flats, ", nut_thick, " mm thick, radial clearance ",
           thread_clearance));
  echo(str("lid hole ", lid_hole_d(), " mm; max lid thickness ", max_lid(), " mm"));
  echo(str("USB shell ", usb_shell_w, " x ", usb_shell_h,
           " opening ", usb_w, " x ", usb_h,
           " center z ", usb_zc(), " y ", esp_cy(), " proud ", usb_proud));
  echo(str("ESP seat z ", esp_seat(), " center y ", esp_cy(),
           " PCB usb edge x ", esp_x0(),
           " rear edge x ", esp_rear_x(), " stop x ", esp_stop_x()));
  echo(str("ledge ", esp_lip, " mm under the PCB, inner y ",
           lip_inner(-1), " to ", lip_inner(1),
           " opening ", lip_inner(1) - lip_inner(-1), " mm across"));
  echo(str("chip leg d ", chip_leg_d, " at x ", chip_leg_x(),
           " y ", esp_cy(), " gap ", chip_leg_gap,
           " (negative overlaps the chip) length ",
           body_h() - (esp_seat() + esp_t + esp_comp) - chip_leg_gap));
  echo(str("shell length assumed ", usb_shell_len,
           " on-board depth ", usb_shell_len - usb_overhang,
           " buttons ", button_behind_shell, " mm behind that"));
  echo(str("BOOT from USB edge ", boot_from_usb, " board y ", boot_y,
           " case y ", esp_cy() + boot_y,
           "; RST from USB edge ", rst_from_usb, " board y ", rst_y,
           " case y ", esp_cy() + rst_y));
  echo(str("button case x ", esp_x0() + boot_from_usb));
  echo(str("M3 pilot ", m3_pilot, " at radius ", hole_r,
           " from the axis; pilot starts at z=1.0 so it stays out of the bore"));
  assert(pipe_bore / 2 > need_r + 0.35,
         str("Bore clips the FoV cone. Need pipe_bore > ", 2 * (need_r + 0.35)));
  assert(pipe_r_minor() > pipe_bore / 2 + 1.2,
         "Thread root breaks into the bore. Reduce depth or enlarge pipe_od.");
  assert(max_lid() > 0, "Nut is thicker than the pipe.");
  assert(header_relief_d < seat_z - 0.6, "Header pocket breaks through the floor.");
  assert(sens_cy() + sens_body_w / 2 - header_relief_w > aperture_y() / 2 + 1.0,
         "Header pocket runs into the aperture.");
  assert(esp_stop_x() + 1.6 < ix1 - 0.4, "Rear stop runs into the end wall.");
  // The sensor, plus 0.6 mm, has to drop straight through the opening.
  assert(lip_inner(1) > sens_cy() + sens_body_w / 2 + 0.6,
         "+Y ledge blocks the sensor");
  assert(lip_inner(-1) < sens_cy() - sens_body_w / 2 - 0.6,
         "-Y ledge blocks the sensor");
  assert(ix1 > sens_overall_l() / 2 + 0.8, "Cavity clips the sensor tab");
  assert(ix0 < -sens_overall_l() / 2 - 0.8, "Cavity clips the sensor tab");
  assert(boss_y_pos - boss_od / 2 > esp_edge(1) + 0.3,
         "+Y cover boss meets the ESP32");
  assert(boss_y_neg + boss_od / 2 < esp_edge(-1) - 0.3,
         "-Y cover boss meets the ESP32");
  // The only cover leg is the 5 mm one on the chip, 8 mm from the antenna
  // edge and on the board centerline. The paperclip tubes sit on the shell
  // edges, 8.35 mm from the USB edge.
  tube_r = (clip_d + 1.8) / 2;
  leg_dx = (esp_l - chip_leg_from_rear) - boot_from_usb;
  leg_dy = usb_shell_w / 2;
  assert(sqrt(leg_dx * leg_dx + leg_dy * leg_dy) > tube_r + chip_leg_d / 2 + 0.8,
         "Paperclip tube hits the chip leg");
  assert(boot_from_usb - tube_r > (usb_shell_len - usb_overhang) + 0.6,
         "Paperclip tube hits the USB shell");
  // The cover is mirrored in Y for printing, then turned over about X,
  // which mirrors Y again. Installed Y is therefore the case Y below.
  boot_case = esp_cy() + boot_y;
  rst_case = esp_cy() + rst_y;
  echo(str("buttons installed case y BOOT ", boot_case, " RST ", rst_case,
           " midpoint ", (boot_case + rst_case) / 2,
           " USB opening y ", esp_cy()));
  assert(abs((boot_case + rst_case) / 2 - esp_cy()) < 0.05,
         "Paperclip holes are not centered on the USB opening");
}

// ---------------------------------------------------------------------------
module rounded_rect(x0, y0, x1, y1, r) {
  hull()
    for (px = [x0 + r, x1 - r], py = [y0 + r, y1 - r])
      translate([px, py])
        circle(r = r, $fn = 28);
}

module rounded_box(x0, y0, x1, y1, z0, z1, r) {
  translate([0, 0, z0])
    linear_extrude(z1 - z0)
      rounded_rect(x0, y0, x1, y1, r);
}

module thread_prism(r_root, depth) {
  crest = thread_pitch / 16;
  root_y = thread_pitch / 2 - thread_pitch / 8;
  thick = 1.15;
  rotate([90, 0, 0])
    linear_extrude(thick, center = true)
      polygon([
        [r_root - 0.25, -root_y],
        [r_root + depth, -crest],
        [r_root + depth,  crest],
        [r_root - 0.25,  root_y]
      ]);
}

module thread_tooth(r_root, depth, length) {
  n = max(2, floor(length / thread_pitch * thread_slices));
  dz = length / n;
  da = 360 * (length / thread_pitch) / n;
  for (i = [0:n - 1])
    hull() {
      rotate([0, 0,  i * da]) translate([0, 0, i * dz]) thread_prism(r_root, depth);
      rotate([0, 0, (i + 1) * da]) translate([0, 0, (i + 1) * dz]) thread_prism(r_root, depth);
    }
}

module thread_solid(r_root, depth, length) {
  cylinder(r = r_root, h = length, $fn = 72);
  thread_tooth(r_root, depth, length);
}

module stadium_x(yc, zc, x0, x1, w, h) {
  r = h / 2;
  span = max(w - h, 0.02);
  translate([(x0 + x1) / 2, yc, zc])
    rotate([0, 90, 0])
      hull() {
        translate([0, -span / 2, 0])
          cylinder(r = r, h = abs(x1 - x0) + 0.4, center = true, $fn = 40);
        translate([0,  span / 2, 0])
          cylinder(r = r, h = abs(x1 - x0) + 0.4, center = true, $fn = 40);
      }
}

// ---------------------------------------------------------------------------
module optical_void() {
  z0 = seat_z - sens_chip_h - air_gap;
  z1 = -pipe_len - 0.4;
  path = z0 - z1;
  g = path * tan(cone_half);
  ax = aperture_x();
  ay = aperture_y();
  hull() {
    translate([0, 0, z0])
      cube([ax, ay, 0.04], center = true);
    translate([0, 0, z1])
      cube([ax + 2 * g, ay + 2 * g, 0.04], center = true);
  }
  // Round bore through the pipe only. It stops just above the lid face.
  // A cylinder carried up into the floor would meet the header pocket: the
  // pin row sits inside this radius. The cone through the floor is much
  // smaller than the bore, so the top of the pipe has a ledge around the
  // window. That ledge is the floor the module sits on.
  translate([0, 0, -pipe_len - 0.5])
    cylinder(d = pipe_bore, h = pipe_len + 0.7, $fn = 72);
  // Can pocket through the seat, so the hole is open under the chip.
  translate([-ax / 2, -ay / 2, z0 - 0.15])
    cube([ax, ay, seat_z - z0 + 0.3]);
}

// 2 mm pocket under the header row, on the +Y long edge. Pin tails point
// down into this. It stops 1 mm above the lid face.
module header_relief() {
  y1 = sens_cy() + sens_body_w / 2 + 0.6;
  y0 = sens_cy() + sens_body_w / 2 - header_relief_w;
  translate([sens_cx() - header_relief_l / 2, y0, seat_z - header_relief_d])
    cube([header_relief_l, y1 - y0, header_relief_d + 0.08]);
}

// Pilots stop at z = 1. A deeper hole would break into the 18 mm bore:
// the hole centers are only ~10.2 mm from the axis.
module screw_pilots() {
  if (use_sensor_screws)
    for (s = [-1, 1])
      translate([sens_cx() + s * sens_hole_pitch / 2, sens_cy(), 1.00])
        cylinder(d = m3_pilot, h = seat_z - 1.00 + 0.06, $fn = 20);
}

// Local +X points away from the board. Origin is the board edge, on the seat.
module edge_snap(pcb_t) {
  ft = 1.20;
  gap = 0.34;
  fw = 5.2;
  hook = 0.70;
  ledge = 0.50 + pcb_t + 0.22;
  top = ledge + 0.85;
  translate([gap, fw / 2, -0.45])
    rotate([90, 0, 0])
      linear_extrude(fw)
        polygon([
          [0, 0],
          [ft, 0],
          [ft, top],
          [-hook, top],
          [-hook, ledge],
          [0, ledge - hook],
          [0, 0]
        ]);
}

// Two snaps on the long edge opposite the header. The screws in the tab
// holes are the real clamp; the snaps hold the board while they go in.
module sensor_snaps() {
  edge_y = sens_cy() - sens_body_w / 2;
  for (x = [-3.2, 3.2])
    translate([sens_cx() + x, edge_y, seat_z])
      rotate([0, 0, -90])
        edge_snap(sens_t);
}

// Ledge the ESP32 sits on. The middle is open so the sensor, tabs and
// header, and a screwdriver on the M3 screws, all pass straight down.
// Each long edge is a rail from the case wall in to esp_lip under the PCB,
// with a 45° chamfer on the underside (the case prints pipe-down). The rear
// stop is only at those two edges: a wall across the middle would block the
// half of the sensor that sits past the ESP32's antenna end.
module esp_channel() {
  x1 = esp_stop_x() + 1.6;
  for (s = [-1, 1]) {
    ye = esp_edge(s);
    yi = lip_inner(s);
    yo = s > 0 ? iy1 + 0.02 : iy0 - 0.02;
    // Rail outside the PCB, down to the floor. 0.3 mm of overlap into the
    // ledge so the two pieces are one volume.
    y0 = min(ye, yo) - (s > 0 ? 0.3 : 0);
    y1 = max(ye, yo) + (s < 0 ? 0.3 : 0);
    translate([ix0, min(y0, y1), 0.50])
      cube([x1 - ix0, abs(y1 - y0), esp_seat() - 0.50]);
    // Flat ledge plus the 45° chamfer under it. Extruded along X.
    // rotate(Y, 90) maps an extruded [[-z, y]] polygon onto +X, +Y, +Z.
    z_top = esp_seat();
    z_lip = z_top - plate_t;
    z_ch = z_lip - esp_lip;
    translate([ix0, 0, 0])
      rotate([0, 90, 0])
        linear_extrude(x1 - ix0)
          polygon([
            [-z_top, yi],
            [-z_top, ye + s * 0.3],
            [-z_ch, ye + s * 0.3],
            [-z_ch, ye],
            [-z_lip, yi]
          ]);
    // Locating wall, only as tall as the 1.2 mm PCB, just outside the edge.
    translate([ix0,
               esp_edge(s) + s * tol / 2 - (s > 0 ? 0 : ch_wall),
               esp_seat() - 0.04])
      cube([esp_stop_x() + 0.4 - ix0, ch_wall, esp_t + 0.04]);
    // Rear stop, bearing on the antenna edge, only beside the opening.
    translate([esp_stop_x(),
               min(yi, ye + s * (tol / 2 + ch_wall)),
               esp_seat() - 0.04])
      cube([1.6, abs(ye + s * (tol / 2 + ch_wall) - yi), esp_t + 0.04]);
  }
}

module corner_bosses() {
  for (p = [[boss_x_usb, boss_y_neg], [boss_x_usb, boss_y_pos],
            [boss_x_ant, boss_y_neg], [boss_x_ant, boss_y_pos]])
    translate([p[0], p[1], 0.4])
      cylinder(d = boss_od, h = body_h() - 0.4, $fn = 28);
}

// Cut after the rails are unioned, or a rail would plug the pilot.
module cover_screw_pilots() {
  for (p = [[boss_x_usb, boss_y_neg], [boss_x_usb, boss_y_pos],
            [boss_x_ant, boss_y_neg], [boss_x_ant, boss_y_pos]])
    translate([p[0], p[1], body_h() - 7.4])
      cylinder(d = screw_pilot, h = 7.8, $fn = 20);
}

module usb_cut() {
  w = usb_shell_w + usb_extra;
  h = usb_shell_h + usb_extra;
  zc = usb_zc();
  ox = ix0 - wall;
  stadium_x(esp_cy(), zc, ox - 0.4, ix0 + 0.6, w, h);
  lip_face = ix0 - usb_lip;
  stadium_x(esp_cy(), zc, ox - 0.4, lip_face, w + 1.8, h + 1.6);
}

module pipe_body() {
  translate([0, 0, -pipe_len])
    cylinder(r = pipe_r_minor() - 0.45, h = 0.85, $fn = 72);
  translate([0, 0, -pipe_len + 0.7])
    thread_solid(pipe_r_minor(), thread_depth(), pipe_len - 0.85);
}

module case_body() {
  difference() {
    union() {
      rounded_box(ix0 - wall, iy0 - wall, ix1 + wall, iy1 + wall, 0, body_h(), corner_r);
      pipe_body();
    }
    translate([ix0, iy0, seat_z])
      cube([ix1 - ix0, iy1 - iy0, body_h()]);
    optical_void();
    header_relief();
    screw_pilots();
    usb_cut();
  }
}

module case() {
  difference() {
    union() {
      case_body();
      sensor_snaps();
      esp_channel();
      corner_bosses();
    }
    cover_screw_pilots();
  }
}

// ---------------------------------------------------------------------------
// Cover prints outer-face down. Turning it over about the case X axis keeps
// the notch on the USB side and mirrors Y. The model below is drawn in case
// coordinates and then mirrored in Y, so that second mirror puts every
// feature back on its case coordinate. The outline, the screw holes, the
// chip leg, the paperclip holes and the USB notch all go through that one
// mirror. Doing it to only some of them is what put the holes off the notch.
function cover_y(case_y) = -case_y;

module cover_legs() {
  // One 5 mm leg, on the chip, 8 mm from the antenna edge. Case Y. Negative
  // chip_leg_gap makes it longer than the air gap, so it presses the chip.
  h_chip = body_h() - (esp_seat() + esp_t + esp_comp) - chip_leg_gap;
  if (h_chip > 0.4)
    translate([chip_leg_x(), esp_cy(), cover_t - 0.02])
      cylinder(d = chip_leg_d, h = h_chip, $fn = 40);
}

module cover() {
  mirror([0, 1, 0])
    cover_in_case_pose();
}

module cover_in_case_pose() {
  ox0 = ix0 - wall; oy0 = iy0 - wall;
  ox1 = ix1 + wall; oy1 = iy1 + wall;
  brim = lip_gap + lip_t;
  tube = body_h() - (esp_seat() + esp_t + button_h) - button_gap;
  od = clip_d + 1.8;
  notch_w = usb_shell_w + usb_extra + 3;
  difference() {
    union() {
      linear_extrude(cover_t)
        rounded_rect(ox0 - brim, oy0 - brim, ox1 + brim, oy1 + brim, corner_r + brim);
      translate([0, 0, cover_t - 0.02])
        linear_extrude(lip_h)
          difference() {
            rounded_rect(ox0 - brim, oy0 - brim, ox1 + brim, oy1 + brim, corner_r + brim);
            rounded_rect(ox0 - lip_gap, oy0 - lip_gap, ox1 + lip_gap, oy1 + lip_gap,
                         max(corner_r - lip_gap, 0.4));
          }
      if (tube > 0.4)
        for (p = [[boot_from_usb, boot_y], [rst_from_usb, rst_y]])
          translate([esp_x0() + p[0], esp_cy() + p[1], cover_t - 0.05])
            cylinder(d = od, h = tube + 0.05, $fn = 24);
      cover_legs();
    }
    for (p = [[boss_x_usb, boss_y_neg], [boss_x_usb, boss_y_pos],
              [boss_x_ant, boss_y_neg], [boss_x_ant, boss_y_pos]]) {
      translate([p[0], p[1], -0.2])
        cylinder(d = screw_clear, h = cover_t + lip_h + 0.6, $fn = 22);
      translate([p[0], p[1], -0.05])
        cylinder(d = screw_head_d, h = screw_head_h + 0.05, $fn = 28);
    }
    // Notch centered on the USB opening (case y = esp_cy), not on y = 0.
    // Wider than the shell so the lip does not land on it, and so the cover
    // only fits one way around.
    translate([ox0 - brim - 0.2, esp_cy() - notch_w / 2, cover_t])
      cube([brim + lip_gap + 0.6, notch_w, lip_h + 0.3]);
    for (p = [[boot_from_usb, boot_y], [rst_from_usb, rst_y]])
      translate([esp_x0() + p[0], esp_cy() + p[1], -0.3])
        cylinder(d = clip_d, h = cover_t + max(tube, 0) + 0.8, $fn = 24);
    // Letters sit 2.7 mm to +Y of each hole once the cover is on. The outer
    // mirror flips the glyph; turning the cover over flips it back.
    cover_letter(esp_x0() + boot_from_usb, esp_cy() + boot_y + 2.7, "B");
    cover_letter(esp_x0() + rst_from_usb, esp_cy() + rst_y + 2.7, "R");
  }
}

module cover_letter(xc, yc, letter) {
  translate([xc, yc, -0.05])
    linear_extrude(0.50)
      text(letter, size = 2.4, font = "DejaVu Sans:style=Bold",
           halign = "center", valign = "center");
}

module nut() {
  r_root = pipe_r_minor() + thread_clearance;
  difference() {
    cylinder(d = nut_af / cos(30), h = nut_thick, $fn = 6);
    translate([0, 0, -0.3])
      thread_solid(r_root, thread_depth(), nut_thick + 0.6);
    translate([0, 0, -0.1])
      cylinder(r1 = r_root + thread_depth() + 0.8, r2 = r_root - 0.2, h = 1.1, $fn = 48);
  }
}

module test_lid() {
  difference() {
    linear_extrude(lid_thickness)
      offset(r = 3)
        offset(delta = -3)
          square([78, 78], center = true);
    translate([0, 0, -0.3])
      cylinder(d = lid_hole_d(), h = lid_thickness + 0.6, $fn = 72);
  }
}

module section_cut() {
  difference() {
    case();
    translate([-80, 0, -30])
      cube([160, 80, 80]);
  }
}

// ---------------------------------------------------------------------------
report();

if (part == "case") case();
else if (part == "cover") cover();
else if (part == "nut") nut();
else if (part == "test_lid") test_lid();
else if (part == "section") section_cut();
else echo(str("Unknown part ", part));
