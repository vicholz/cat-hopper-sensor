// Cat hopper level sensor — one printed case.
// CC0 1.0. The thread sweep below is original, not copied from a threaded-rod library.
//
// Parts (openscad -D 'part="case"' -o case.stl thisfile.scad):
//   case       body, side USB-C, sensor at the bottom, threaded pipe
//   cover      screws on with four M2.5 self-tappers (no snaps)
//   nut        5 mm hex nut for the pipe
//   test_lid   flat plate with the lid hole
//   section    case cut on Y=0, for checking the bore and the USB opening
//
// Print the case pipe-down, the cover outer-face down, the nut and the
// test lid flat. No supports.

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

/* [Boards — nominal. Estimated values are noted in docs/specifications.md] */
sens_l = 25.0;
sens_w = 10.7;
sens_t = 1.60;
sens_chip_h = 1.00;
sens_back = 2.00;
sensor_hole_pitch = 20;
use_sensor_screws = true;
sensor_chip_dx = 0;
sensor_chip_dy = 0;

esp_l = 22.52;
esp_w = 18.00;
esp_t = 1.60;
esp_comp = 3.40;

/* [USB-C receptacle] */
// Shell outer size from the USB Type-C mechanical spec, as given for this build.
usb_shell_w = 8.94;
usb_shell_h = 3.26;
// Added to both opening dimensions (split both sides).
usb_extra = 0.50;
// Wall left in front of a short (0.8 mm) connector overhang.
usb_lip = 0.85;

/* [Optics] */
aperture_x = 6.20;     // package is 4.40 x 2.40; the rest is placement slack
aperture_y = 4.00;
cone_half = 15;        // 12.5 deg FoV half-angle plus 2.5 deg
air_gap = 0.30;

/* [Part] */
part = "case"; // [case, cover, nut, test_lid, section]

/* [Hidden] */
wall = 1.80;
seat_z = 3.00;                         // sensor PCB, hopper face, above the lid face
wire_gap = 2.50;
corner_r = 2.2;
cover_t = 2.60;
lip_h = 1.40;
lip_t = 1.30;
lip_gap = 0.25;
pilot_d = 1.65;

// Inner cavity. Origin is the sensor center and the pipe axis.
ix0 = -18; ix1 = 18;
iy0 = -15; iy1 = 15;
// ESP32 USB edge, just inside the -X wall. Antenna points +X.
esp_x0 = ix0 + 0.20;
esp_seat = seat_z + sens_t + sens_back + wire_gap; // 9.1
body_h = esp_seat + esp_t + esp_comp + 1.6;        // room above the USB shell

// Bosses sit in the four corners, clear of both boards.
boss_x = 15.3;
boss_y = 12.5;

function pipe_r_major() = pipe_od / 2;
function thread_depth() = (5/8) * thread_pitch * sqrt(3) / 2; // (5/8) of ISO H
function pipe_r_minor() = pipe_r_major() - thread_depth();
function lid_hole_d() = pipe_od + lid_hole_clearance;
// Max lid that still leaves a full nut of thread beyond it.
function max_lid() = pipe_len - nut_thick;

module report() {
  z_face = seat_z - sens_chip_h;                 // optical face
  z_cone = z_face - air_gap;                     // where plastic ends
  path = z_cone - (-pipe_len);
  grow = path * tan(cone_half);
  ex = aperture_x + 2 * grow;
  ey = aperture_y + 2 * grow;
  need_r = sqrt(pow(ex / 2, 2) + pow(ey / 2, 2));
  usb_w = usb_shell_w + usb_extra;
  usb_h = usb_shell_h + usb_extra;
  usb_zc = esp_seat + esp_t + usb_shell_h / 2;
  echo("=== cat hopper case ===");
  echo(str("body outer ", (ix1 - ix0) + 2 * wall, " x ", (iy1 - iy0) + 2 * wall,
           " x ", body_h, " mm above the lid, pipe ", pipe_len, " mm below"));
  echo(str("thread major ", pipe_od, " mm, pitch ", thread_pitch,
           " mm, depth ", thread_depth(), " mm, root dia ", 2 * pipe_r_minor()));
  echo(str("bore ", pipe_bore, " mm; cone circumradius at the pipe end ", need_r));
  echo(str("nut ", nut_af, " mm across flats, ", nut_thick, " mm thick, radial clearance ",
           thread_clearance));
  echo(str("lid hole ", lid_hole_d(), " mm; max lid thickness ", max_lid(),
           " mm (pipe ", pipe_len, " - nut ", nut_thick, ")"));
  echo(str("USB shell ", usb_shell_w, " x ", usb_shell_h,
           " opening ", usb_w, " x ", usb_h,
           " center z ", usb_zc, " above the lid face, y offset 0"));
  echo(str("USB center is ", esp_t + usb_shell_h / 2,
           " mm above the ESP32 seat (shell bottom = PCB top)"));
  assert(pipe_bore / 2 > need_r + 0.35,
         str("Bore clips the FoV cone. Need pipe_bore > ", 2 * (need_r + 0.35)));
  assert(pipe_r_minor() > pipe_bore / 2 + 1.2,
         "Thread root breaks into the bore. Reduce depth or enlarge pipe_od.");
  assert(max_lid() > 0, "Nut is thicker than the pipe.");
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

// One turn's worth of trapezoid, standing in the radial-axial plane and
// only `thick` millimetres wide tangentially. Swept along the helix below.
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

// Helical tooth. z = 0 at the start, growing toward +z.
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

// Core cylinder plus tooth. Used as the pipe wall and, enlarged, as the
// volume subtracted from the nut.
module thread_solid(r_root, depth, length) {
  cylinder(r = r_root, h = length, $fn = 72);
  thread_tooth(r_root, depth, length);
}

// Stadium (obround) extruded through X, centered on the given point.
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
  hull() {
    translate([sensor_chip_dx, sensor_chip_dy, z0])
      cube([aperture_x, aperture_y, 0.04], center = true);
    translate([sensor_chip_dx, sensor_chip_dy, z1])
      cube([aperture_x + 2 * g, aperture_y + 2 * g, 0.04], center = true);
  }
  // Round bore, larger than that frustum, so the opening in the pipe is a
  // clean circle and the cone never touches the wall.
  translate([0, 0, -pipe_len - 0.5])
    cylinder(d = pipe_bore, h = pipe_len + 2.2, $fn = 72);
  // Can pocket: from just below the cone start up through the PCB seat,
  // so the 1 mm chip has air under it and the hole is open at the seat.
  translate([sensor_chip_dx - aperture_x / 2,
             sensor_chip_dy - aperture_y / 2,
             z0 - 0.15])
    cube([aperture_x, aperture_y, seat_z - z0 + 0.3]);
}

module solder_grooves() {
  gw = 2.2;
  for (s = [-1, 1])
    translate([-sens_l / 2 - 0.4,
               s * (sens_w / 2) - (s > 0 ? gw : 0),
               seat_z - 1.05])
      cube([sens_l + 0.8, gw, 1.08]);
}

module screw_pilots() {
  if (use_sensor_screws)
    for (s = [-1, 1])
      translate([s * sensor_hole_pitch / 2, 0, 0.50])
        cylinder(d = pilot_d, h = seat_z - 0.50 + 0.05, $fn = 18);
}

// Local +X points away from the board. Origin is the board edge, on the seat.
module edge_snap(pcb_t) {
  ft = 1.20;
  gap = 0.34;
  fw = 6.4;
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

module sensor_snaps() {
  for (s = [-1, 1])
    translate([s * sens_l / 2, 0, seat_z])
      rotate([0, 0, s > 0 ? 0 : 180])
        edge_snap(sens_t);
}

// Shelves for the ESP32. They stand BESIDE the sensor (|y| >= 9 mm; the
// sensor only reaches 5.35 mm) and never in the sensor footprint.
module esp_supports() {
  y_edge = esp_w / 2;
  shelf_x0 = esp_x0 + 9.5;          // leave the USB-end pins clear for wires
  shelf_x1 = esp_x0 + esp_l - 0.8;
  reach = (iy1 - y_edge);           // out to the inner wall
  for (s = [-1, 1]) {
    translate([shelf_x0,
               s * y_edge - (s > 0 ? 0 : reach + 0.4),
               1.2])
      cube([shelf_x1 - shelf_x0, reach + 0.4, esp_seat - 1.2]);
    for (u = [0.48, 0.78])
      translate([esp_x0 + esp_l * u, s * y_edge, esp_seat])
        rotate([0, 0, s > 0 ? 90 : -90])
          edge_snap(esp_t);
  }
}

module corner_bosses() {
  for (sx = [-1, 1], sy = [-1, 1])
    translate([sx * boss_x, sy * boss_y, 0.4])
      difference() {
        cylinder(d = boss_od, h = body_h - 0.4, $fn = 28);
        translate([0, 0, body_h - 0.4 - 7.2])
          cylinder(d = screw_pilot, h = 7.4, $fn = 20);
      }
}

module usb_cut() {
  w = usb_shell_w + usb_extra;
  h = usb_shell_h + usb_extra;
  zc = esp_seat + esp_t + usb_shell_h / 2;
  ox = ix0 - wall;
  // Through-hole, shell size plus usb_extra.
  stadium_x(0, zc, ox - 0.4, ix0 + 0.3, w, h);
  // Shallow outer mouth so the plug nose is not fighting a sharp lip.
  // The mating hole is the smaller stadium; this is only a lead-in.
  lip_face = ix0 - usb_lip;
  stadium_x(0, zc, ox - 0.4, lip_face, w + 1.8, h + 1.6);
}

module pipe_body() {
  // Lead-in smaller than the nut's minor diameter, then the thread.
  translate([0, 0, -pipe_len])
    cylinder(r = pipe_r_minor() - 0.45, h = 0.85, $fn = 72);
  translate([0, 0, -pipe_len + 0.7])
    thread_solid(pipe_r_minor(), thread_depth(), pipe_len - 0.85);
}

module case_body() {
  difference() {
    union() {
      rounded_box(ix0 - wall, iy0 - wall, ix1 + wall, iy1 + wall, 0, body_h, corner_r);
      pipe_body();
    }
    translate([ix0, iy0, seat_z])
      cube([ix1 - ix0, iy1 - iy0, body_h]);
    optical_void();
    solder_grooves();
    screw_pilots();
    usb_cut();
  }
}

module case() {
  union() {
    case_body();
    sensor_snaps();
    esp_supports();
    corner_bosses();
  }
}

// ---------------------------------------------------------------------------
module cover() {
  ox0 = ix0 - wall; oy0 = iy0 - wall;
  ox1 = ix1 + wall; oy1 = iy1 + wall;
  brim = lip_gap + lip_t;
  difference() {
    union() {
      linear_extrude(cover_t)
        rounded_rect(ox0 - brim, oy0 - brim, ox1 + brim, oy1 + brim, corner_r + brim);
      // Locating lip only. The screws hold it; nothing here is a snap.
      translate([0, 0, cover_t - 0.02])
        linear_extrude(lip_h)
          difference() {
            rounded_rect(ox0 - brim, oy0 - brim, ox1 + brim, oy1 + brim, corner_r + brim);
            rounded_rect(ox0 - lip_gap, oy0 - lip_gap, ox1 + lip_gap, oy1 + lip_gap,
                         max(corner_r - lip_gap, 0.4));
          }
    }
    for (sx = [-1, 1], sy = [-1, 1]) {
      translate([sx * boss_x, sy * boss_y, -0.2])
        cylinder(d = screw_clear, h = cover_t + lip_h + 0.6, $fn = 22);
      translate([sx * boss_x, sy * boss_y, -0.05])
        cylinder(d = screw_head_d, h = screw_head_h + 0.05, $fn = 28);
    }
    // Notch on the USB side so the cover goes on the right way around.
    translate([ox0 - brim - 0.2, -4, cover_t])
      cube([brim + lip_gap + 0.4, 8, lip_h + 0.2]);
  }
}

module nut() {
  r_root = pipe_r_minor() + thread_clearance;
  difference() {
    cylinder(d = nut_af / cos(30), h = nut_thick, $fn = 6);
    translate([0, 0, -0.3])
      thread_solid(r_root, thread_depth(), nut_thick + 0.6);
    // Chamfer the bottom entrance so it finds the pipe lead-in.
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
