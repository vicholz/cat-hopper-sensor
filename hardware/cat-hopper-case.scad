// Cat hopper level sensor — printable case
// CC0 1.0 — see LICENSE
//
// Variants (Customizer, or: openscad -D 'part="case_a"' -o case_a.stl)
//   case_a / cover_a   Side USB. ESP32 stacked flat above the sensor.
//   case_b / cover_b   Top USB. ESP32 stands vertically beside the sensor.
//   case_c / cover_c   Side USB, low profile. Boards side by side.
//   test_lid           Plate with the lid hole, to test the snap now.
//   preview_*          Colored views for the README (not for printing).
//
// Cases export plug-down. Covers export plate-down. No supports.
//
// WHEN THE HOPPER LID IS KNOWN, change the Lid interface block and re-export
// the case plus test_lid:
//   lid_hole_shape, lid_hole_d (or lid_hole_x / lid_hole_y), lid_thickness,
//   plug_protrusion, tol.

/* [Lid interface — edit these when the hopper lid is specified] */
lid_thickness = 3.0; // [1:0.2:15]
lid_hole_shape = "round"; // [round, rect]
lid_hole_d = 18.0; // [12:0.2:40]
lid_hole_x = 28.0; // [14:0.2:50]
lid_hole_y = 16.0; // [12:0.2:40]
plug_protrusion = 3.2; // [1:0.2:12]

/* [Printer clearance] */
// Added to board pockets (total) and subtracted from the plug vs the hole.
tol = 0.30; // [0.10:0.05:0.80]

/* [Sensor board] */
sens_l = 25.0;
sens_w = 10.7;
sens_t = 1.60;           // estimated FR4
sens_chip_h = 1.00;      // ST VL53L0X package height
sens_back = 2.00;        // keepout above the back of the sensor PCB
sensor_hole_pitch = 20;  // estimated hole-center distance
sensor_hole_d = 2.2;     // hole diameter as specified; not from a drawing
use_sensor_screws = true;
sensor_chip_dx = 0; // [-4:0.1:4]
sensor_chip_dy = 0; // [-3:0.1:3]

/* [ESP32-C3 Super Mini] */
esp_l = 22.52;
esp_w = 18.00;
esp_t = 1.60;            // estimated FR4
esp_comp = 3.40;         // keepout above the PCB; USB shell is 3.2 tall

/* [Optics] */
aperture_x = 6.20;       // opening at the can; package is 4.40 x 2.40
aperture_y = 4.00;
cone_half = 15;          // 12.5 deg FoV half-angle plus 2.5 deg margin
air_gap = 0.30;

/* [Part] */
part = "case_a"; // [case_a, cover_a, case_b, cover_b, case_c, cover_c, test_lid, preview_a, preview_b, preview_c, preview_a_section, preview_assembly]

/* [Hidden] */
wall = 1.80;
cover_t = 1.60;
lip_t = 1.50;
lip_h = 4.20;
lip_gap = 0.15;
arm_inset = 1.90;
arm_t = 1.50;
arm_w = 8.0;
hook_reach = 0.85;
seat_z = 3.00;
usb_hole_w = 11.2;
usb_hole_h = 4.80;
usb_lip = 0.90;
usb_shell_h = 3.26;
corner_r = 2.0;
tongue_t = 0.95;
tongue_ang = 34;
hook_proud = 0.80;
flex_gap = 0.90;
pilot_d = 1.65;

// Inner cavities. Origin = sensor center = plug axis.
a_x0 = -16; a_x1 = 16; a_y0 = -12; a_y1 = 12;
a_esp_x0 = -15.80;
a_esp_seat = seat_z + sens_t + sens_back + 2.60; // 9.2
a_h = 16.6;

b_x0 = -16; b_x1 = 16;
b_y0 = -(sens_w / 2 + 1.6);
b_back_y = sens_w / 2 + 3.2;
b_y1 = b_back_y + esp_t + esp_comp + 1.8;
b_esp_z0 = seat_z + 0.70;
b_h = b_esp_z0 + esp_l + 0.55;

c_x0 = -16; c_x1 = 16;
c_y0 = -(sens_w / 2 + 1.6);
c_esp_y0 = sens_w / 2 + 3.6;
c_esp_x0 = -15.80;
c_y1 = c_esp_y0 + esp_w + 2.8;
c_h = seat_z + esp_t + esp_comp + 2.15;

function plug_r() = (lid_hole_d - tol) / 2;
function plug_len() = lid_thickness + plug_protrusion;
function cone_start_z() = seat_z - sens_chip_h - air_gap;
function cone_exit_z() = -plug_len();
function cone_path() = cone_start_z() - cone_exit_z();
function cone_grow() = cone_path() * tan(cone_half);
function exit_x() = aperture_x + 2 * cone_grow();
function exit_y() = aperture_y + 2 * cone_grow();

module report_fit() {
  hx = exit_x() / 2 + abs(sensor_chip_dx);
  hy = exit_y() / 2 + abs(sensor_chip_dy);
  need = sqrt(hx * hx + hy * hy);
  echo("=== cat-hopper-case ===");
  echo(str("cone path ", cone_path(), " mm, +", cone_grow(), " mm/side"));
  echo(str("opening ", aperture_x, "x", aperture_y, " at the can, ",
           exit_x(), "x", exit_y(), " at the snout"));
  echo(str("seat z ", seat_z, " optical-face z ", seat_z - sens_chip_h));
  if (lid_hole_shape == "round") {
    echo(str("plug OD ", 2 * plug_r(), " in hole ", lid_hole_d,
             " (radial wall outside cone ", plug_r() - need, ")"));
    assert(plug_r() > need + 1.0,
           str("lid_hole_d too small for the FoV cone. Need at least ",
               2 * (need + 1.0 + tol / 2), " mm."));
    if (use_sensor_screws) {
      inner = sensor_hole_pitch / 2 - pilot_d / 2;
      echo(str("screw pilot inner x ", inner, " plug r ", plug_r()));
      assert(inner > plug_r() + 0.20,
             "Screw pilot breaks into the plug. Measure sensor_hole_pitch or set use_sensor_screws=false.");
    }
  } else {
    assert((lid_hole_x - tol) / 2 > hx + 1.0 && (lid_hole_y - tol) / 2 > hy + 1.0,
           "Rectangular hole is too small for the FoV cone.");
  }
  echo(str("A outer ", (a_x1 - a_x0) + 2 * wall, " x ", (a_y1 - a_y0) + 2 * wall,
           " x ", a_h, " above lid"));
  echo(str("B outer ", (b_x1 - b_x0) + 2 * wall, " x ", (b_y1 - b_y0) + 2 * wall,
           " x ", b_h, " above lid"));
  echo(str("C outer ", (c_x1 - c_x0) + 2 * wall, " x ", (c_y1 - c_y0) + 2 * wall,
           " x ", c_h, " above lid"));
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

// Annular sector, world Z, zero at z0. ang in degrees, centered on +X
// before any rotate() the caller applies.
module annular_sector(r_in, r_out, ang, z0, z1) {
  h = max(z1 - z0, 0.02);
  translate([0, 0, z0])
    intersection() {
      difference() {
        cylinder(r = r_out, h = h, $fn = 72);
        translate([0, 0, -0.04])
          cylinder(r = max(r_in, 0.01), h = h + 0.08, $fn = 72);
      }
      linear_extrude(h + 0.02)
        polygon([
          [0, 0],
          [(r_out + 3) * cos(-ang / 2), (r_out + 3) * sin(-ang / 2)],
          [(r_out + 3) * cos( ang / 2), (r_out + 3) * sin( ang / 2)]
        ]);
    }
}

// Profile in the XZ plane (x radial, z up), extruded symmetrically along Y.
module xz_extrude(points, width) {
  translate([0, width / 2, 0])
    rotate([90, 0, 0])
      linear_extrude(width)
        polygon(points);
}

// ---------------------------------------------------------------------------
// Plug. World Z: tip at cone_exit_z(), flange plane at z=0, overlap into floor.
// ---------------------------------------------------------------------------
module plug_hooks_round() {
  r = plug_r();
  // Local to a hook whose catch face is at world z = -lid_thickness - 0.20.
  ledge = -lid_thickness - 0.20;
  ramp = max(plug_protrusion - 1.05, 1.35);
  for (ang = [0 : 120 : 240])
    rotate([0, 0, ang])
      translate([r - 0.05, 0, ledge - ramp])
        xz_extrude([[0, 0], [hook_proud, ramp], [0, ramp]], 4.6);
}

module plug_reliefs_round() {
  r = plug_r();
  z0 = cone_exit_z() + 1.20;
  z1 = seat_z - 0.40;
  kerf = 8;
  for (ang = [0 : 120 : 240])
    rotate([0, 0, ang]) {
      annular_sector(r - tongue_t - flex_gap, r - tongue_t + 0.04,
                     tongue_ang, z0, z1);
      rotate([0, 0, tongue_ang / 2])
        annular_sector(r - tongue_t - flex_gap - 0.2, r + 0.40, kerf, z0, z1);
      rotate([0, 0, -tongue_ang / 2 - kerf])
        annular_sector(r - tongue_t - flex_gap - 0.2, r + 0.40, kerf, z0, z1);
    }
}

module tip_chamfer(r) {
  translate([0, 0, cone_exit_z() - 0.02])
    difference() {
      cylinder(r = r + 1.4, h = 0.55, $fn = 72);
      translate([0, 0, -0.08])
        cylinder(r1 = r - 0.50, r2 = r + 0.20, h = 0.80, $fn = 72);
    }
}

module round_plug_solid() {
  r = plug_r();
  difference() {
    union() {
      translate([0, 0, cone_exit_z()])
        cylinder(r = r, h = plug_len() + 0.55, $fn = 96);
      plug_hooks_round();
    }
    plug_reliefs_round();
    tip_chamfer(r);
  }
}

module rect_plug_solid() {
  px = lid_hole_x - tol;
  py = lid_hole_y - tol;
  rr = 1.2;
  ledge = -lid_thickness - 0.20;
  ramp = max(plug_protrusion - 1.05, 1.35);
  z0 = cone_exit_z() + 1.20;
  z1 = seat_z - 0.40;
  tw = min(8, px - 6);
  difference() {
    union() {
      translate([0, 0, cone_exit_z()])
        linear_extrude(plug_len() + 0.55)
          offset(r = rr)
            offset(delta = -rr)
              square([px - 2 * rr, py - 2 * rr], center = true);
      for (s = [-1, 1])
        translate([0, s * (py / 2), ledge - ramp])
          rotate([s > 0 ? 90 : -90, 0, 0])
            linear_extrude(tw, center = true)
              polygon([[0, 0], [hook_proud, ramp], [0, ramp]]);
    }
    for (s = [-1, 1]) {
      translate([-tw / 2, s * (py / 2) - (s > 0 ? tongue_t + flex_gap : 0), z0])
        cube([tw, tongue_t + flex_gap, z1 - z0 + 0.02]);
      // Keep only a tongue of thickness tongue_t: the cut above is the slot
      // BEHIND the tongue, so it should NOT include the outer tongue_t.
    }
  }
}

// The rect slot above is too deep (it includes the tongue). Rebuild rect
// relief properly in rect_plug_solid by replacing that loop. Done below
// via a cleaner module used instead.

module rect_plug() {
  px = lid_hole_x - tol;
  py = lid_hole_y - tol;
  rr = 1.2;
  ledge = -lid_thickness - 0.20;
  ramp = max(plug_protrusion - 1.05, 1.35);
  z0 = cone_exit_z() + 1.20;
  z1 = seat_z - 0.40;
  tw = min(7.5, py > px ? py - 6 : px - 6);
  difference() {
    union() {
      translate([0, 0, cone_exit_z()])
        linear_extrude(plug_len() + 0.55)
          offset(r = rr)
            offset(delta = -rr)
              square([px - 2 * rr, py - 2 * rr], center = true);
      // Hooks on ±Y, catch facing +Z.
      for (s = [-1, 1])
        translate([-tw / 2 + 0.4, s * (py / 2 - 0.02), ledge - ramp])
          cube_hook(tw - 0.8, hook_proud, ramp, s);
    }
    for (s = [-1, 1]) {
      // Slot behind the tongue.
      translate([-tw / 2, s * (py / 2 - tongue_t - flex_gap), z0])
        cube([tw, flex_gap, z1 - z0]);
      // Side kerfs through the wall.
      for (k = [-1, 1])
        translate([k * (tw / 2) - 0.4,
                   s * (py / 2 - tongue_t - flex_gap - 0.1),
                   z0])
          cube([0.85, tongue_t + flex_gap + 0.5, z1 - z0]);
    }
  }
}

// A ramp hook sitting on a face whose outward normal is +Y when s==1.
// Implemented as a Y-pointing wedge: base on the face, proud along s*Y.
module cube_hook(w, proud, ramp, s) {
  // polygon in the YZ plane, extruded in X.
  translate([0, 0, 0])
    rotate([90, 0, 90])
      linear_extrude(w)
        polygon(s > 0
          ? [[0, 0], [ramp, proud], [ramp, 0]]
          : [[0, 0], [ramp, -proud], [ramp, 0]]);
}

module plug_solid() {
  if (lid_hole_shape == "round")
    round_plug_solid();
  else
    rect_plug();
}

module optical_voids() {
  hull() {
    translate([sensor_chip_dx, sensor_chip_dy, cone_start_z()])
      cube([aperture_x, aperture_y, 0.04], center = true);
    translate([sensor_chip_dx, sensor_chip_dy, cone_exit_z() - 0.25])
      cube([exit_x(), exit_y(), 0.04], center = true);
  }
  // Can pocket from the cone start up through the seat.
  translate([sensor_chip_dx, sensor_chip_dy, cone_start_z() - 0.02])
    cube([aperture_x, aperture_y, seat_z - cone_start_z() + 0.08], center = true);
  // Solder relief under both long edges, outside the optical window.
  gw = 2.3;
  for (s = [-1, 1])
    translate([-sens_l / 2 - 0.3,
               s * (sens_w / 2) - (s > 0 ? gw : 0),
               seat_z - 1.1])
      cube([sens_l + 0.6, gw, 1.12]);
}

module screw_pilots() {
  if (use_sensor_screws)
    for (s = [-1, 1])
      translate([s * sensor_hole_pitch / 2, 0, 0.45])
        cylinder(d = pilot_d, h = seat_z - 0.45 + 0.04, $fn = 18);
}

// ---------------------------------------------------------------------------
// Snaps. Local +X is away from the board; the hook reaches back over it.
// Origin is the board edge, on the seat plane.
// ---------------------------------------------------------------------------
module edge_snap(pcb_t) {
  ft = 1.20;
  gap = 0.34;
  fw = 7.0;
  hook = 0.70;
  ledge = 0.50 + pcb_t + 0.22;
  top = ledge + 0.85;
  translate([gap, fw / 2, -0.50])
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

// Flat ESP32. When `seat` is the case floor the board sits on the floor and
// only the snaps are added. When it is stacked, vertical ribs hold it up.
module esp_flat(x0, y_center, seat) {
  yb0 = y_center - esp_w / 2;
  yb1 = y_center + esp_w / 2;
  rx0 = x0 + 11.5;
  rx1 = x0 + esp_l - 1.0;
  if (seat > seat_z + 2) {
    for (yb = [yb0, yb1]) {
      dir = yb >= y_center ? 1 : -1;
      translate([rx0, yb - (dir > 0 ? 0.2 : 1.9), seat_z - 0.15])
        cube([rx1 - rx0, 2.1, seat - seat_z + 0.15]);
    }
    // Post under the antenna edge so the end snap is rooted, and so the
    // board cannot slide into the USB opening.
    translate([x0 + esp_l - 0.6, y_center - 3.2, seat_z - 0.15])
      cube([2.0, 6.4, seat - seat_z + 0.15]);
  }
  mid = (rx0 + rx1) / 2;
  translate([mid, yb1, seat])
    rotate([0, 0, 90])
      edge_snap(esp_t);
  translate([mid, yb0, seat])
    rotate([0, 0, -90])
      edge_snap(esp_t);
  translate([x0 + esp_l, y_center, seat])
    edge_snap(esp_t);
}

// Vertical ESP32 cradle around the antenna half. USB-end pins stay exposed.
module esp_cradle() {
  z0 = b_esp_z0;
  z1 = b_esp_z0 + 12;
  yb = b_back_y;
  lip = 0.85;
  play = 0.32;
  translate([-esp_w / 2 + 2.2, yb, seat_z - 0.05])
    cube([esp_w - 4.4, esp_t, z0 - seat_z + 0.05]);
  for (s = [-1, 1]) {
    // Post outboard of the edge, with lips in front of and behind the PCB.
    translate([s * (esp_w / 2 + play) - (s > 0 ? 0 : 2.3),
               yb - lip,
               seat_z - 0.05])
      cube([2.3, esp_t + 2 * lip, z1 - seat_z + 0.05]);
    // Groove the PCB slides down.
    translate([s * (esp_w / 2) - (s > 0 ? 0 : 1.6),
               yb - 0.04,
               z0])
      cube([1.6 + play, esp_t + play, z1 - z0 + 0.4]);
  }
}

module usb_opening(y_c, z_c, x_inner, x_outer) {
  xa = min(x_inner, x_outer) - 0.3;
  xb = max(x_inner, x_outer) + 0.3;
  translate([xa, y_c - usb_hole_w / 2, z_c - usb_hole_h / 2])
    cube([xb - xa, usb_hole_w, usb_hole_h]);
  dir = x_outer < x_inner ? -1 : 1;
  lip_face = x_inner + dir * usb_lip;
  ba = min(lip_face, x_outer) - 0.25;
  bb = max(lip_face, x_outer) + 0.25;
  bw = usb_hole_w + 3.2;
  bh = usb_hole_h + 2.6;
  translate([ba, y_c - bw / 2, z_c - bh / 2])
    cube([bb - ba, bw, bh]);
}

// ---------------------------------------------------------------------------
module shell_and_plug(x0, y0, x1, y1, h) {
  difference() {
    union() {
      rounded_box(x0 - wall, y0 - wall, x1 + wall, y1 + wall, 0, h, corner_r);
      plug_solid();
    }
    translate([x0, y0, seat_z])
      cube([x1 - x0, y1 - y0, h]);
    optical_voids();
    screw_pilots();
  }
}

// Cover snap arm. Local +X is outward; the hook reaches toward -X (the wall).
// Origin sits on the arm's inner face.
module cover_arm(h) {
  ledge = h - lip_h - 0.10;
  z0 = ledge - 6.5;
  ah = ledge - z0;
  translate([0, arm_w / 2, z0])
    rotate([90, 0, 0])
      linear_extrude(arm_w)
        polygon([
          [0, 0],
          [arm_t, 0],
          [arm_t, ah + 0.2],
          [-hook_reach, ah + 0.2],
          [-hook_reach, ah + 0.2 - 0.90],
          [0, ah + 0.2 - 0.90 - hook_reach]
        ]);
  // Foot bridges back into the case wall (local -X).
  translate([-arm_inset - 0.30, -(arm_w / 2) + 0.6, z0])
    cube([arm_inset + 0.55, arm_w - 1.2, 2.3]);
}

module cover_arms(x0, y0, x1, y1, h) {
  mx = (x0 + x1) / 2;
  my = (y0 + y1) / 2;
  // +Y wall: local +X -> world +Y
  translate([mx, y1 + wall + arm_inset, 0])
    rotate([0, 0, 90])
      cover_arm(h);
  // -Y wall
  translate([mx, y0 - wall - arm_inset, 0])
    rotate([0, 0, -90])
      cover_arm(h);
  // +X wall (opposite the side USB opening)
  translate([x1 + wall + arm_inset, my, 0])
    cover_arm(h);
}

module case_a() {
  uz = a_esp_seat + esp_t + usb_shell_h / 2;
  union() {
    difference() {
      shell_and_plug(a_x0, a_y0, a_x1, a_y1, a_h);
      usb_opening(0, uz, a_x0, a_x0 - wall);
    }
    sensor_snaps();
    esp_flat(a_esp_x0, 0, a_esp_seat);
    cover_arms(a_x0, a_y0, a_x1, a_y1, a_h);
  }
}

module case_b() {
  union() {
    shell_and_plug(b_x0, b_y0, b_x1, b_y1, b_h);
    sensor_snaps();
    esp_cradle();
    cover_arms(b_x0, b_y0, b_x1, b_y1, b_h);
  }
}

module case_c() {
  uy = c_esp_y0 + esp_w / 2;
  uz = seat_z + esp_t + usb_shell_h / 2;
  union() {
    difference() {
      shell_and_plug(c_x0, c_y0, c_x1, c_y1, c_h);
      usb_opening(uy, uz, c_x0, c_x0 - wall);
      translate([-11, sens_w / 2 + 0.5, seat_z - 1.25])
        cube([22, 2.6, 1.27]);
    }
    sensor_snaps();
    esp_flat(c_esp_x0, uy, seat_z);
    cover_arms(c_x0, c_y0, c_x1, c_y1, c_h);
  }
}

// ---------------------------------------------------------------------------
// Covers, plate on the bed, lip upward (print orientation).
// ---------------------------------------------------------------------------
function letter_for() =
  (part == "cover_b" || part == "preview_b" || part == "case_b") ? "B" :
  (part == "cover_c" || part == "preview_c" || part == "case_c") ? "C" : "A";

module cover_raw(x0, y0, x1, y1, usb_y, side_usb, top_usb) {
  ox0 = x0 - wall; oy0 = y0 - wall;
  ox1 = x1 + wall; oy1 = y1 + wall;
  brim = lip_gap + lip_t;
  difference() {
    union() {
      linear_extrude(cover_t)
        rounded_rect(ox0 - brim, oy0 - brim, ox1 + brim, oy1 + brim, corner_r + brim);
      translate([0, 0, cover_t - 0.02])
        linear_extrude(lip_h)
          difference() {
            rounded_rect(ox0 - brim, oy0 - brim, ox1 + brim, oy1 + brim, corner_r + brim);
            rounded_rect(ox0 - lip_gap, oy0 - lip_gap, ox1 + lip_gap, oy1 + lip_gap,
                         max(corner_r - lip_gap, 0.5));
          }
    }
    // Pry notch on +X, offset from the centered snap arm so the lip
    // under that arm is still there to catch.
    translate([ox1 + lip_gap - 0.1, (y0 + y1) / 2 - 14, cover_t + 0.6])
      cube([brim + 0.6, 8, lip_h]);
    if (side_usb)
      translate([ox0 - brim - 0.3, usb_y - 8, cover_t])
        cube([brim + lip_gap + 0.4, 16, lip_h + 0.2]);
    if (top_usb) {
      translate([-usb_hole_w / 2, b_back_y + esp_t - 0.5, -0.2])
        cube([usb_hole_w, usb_shell_h + 1.8, cover_t + 0.4]);
    }
    translate([(x0 + x1) / 2, (y0 + y1) / 2 + (top_usb ? -9 : 0), cover_t - 0.42])
      linear_extrude(0.48)
        text(letter_for(), size = 5, font = "DejaVu Sans:style=Bold",
             halign = "center", valign = "center");
  }
}

module cover_a() { cover_raw(a_x0, a_y0, a_x1, a_y1, 0, true, false); }
module cover_b() { cover_raw(b_x0, b_y0, b_x1, b_y1, 0, false, true); }
module cover_c() { cover_raw(c_x0, c_y0, c_x1, c_y1, c_esp_y0 + esp_w / 2, true, false); }

// Installed pose: lip hangs down from the rim. mirror([0,0,1]) keeps XY.
module cover_on(h) {
  translate([0, 0, h + cover_t])
    mirror([0, 0, 1])
      children();
}

// ---------------------------------------------------------------------------
module test_lid() {
  difference() {
    linear_extrude(lid_thickness)
      offset(r = 3)
        offset(delta = -3)
          square([84, 84], center = true);
    translate([0, 0, -0.3])
      if (lid_hole_shape == "round")
        cylinder(d = lid_hole_d, h = lid_thickness + 0.6, $fn = 96);
      else
        linear_extrude(lid_thickness + 0.6)
          square([lid_hole_x, lid_hole_y], center = true);
    translate([0, 0, lid_thickness - 0.65])
      if (lid_hole_shape == "round")
        cylinder(d1 = lid_hole_d - 0.1, d2 = lid_hole_d + 1.3, h = 0.85, $fn = 96);
    translate([0, 30, lid_thickness - 0.38])
      linear_extrude(0.42)
        text("TEST LID", size = 4, font = "DejaVu Sans:style=Bold",
             halign = "center", valign = "center");
  }
}

// ---------------------------------------------------------------------------
module mock_sensor() {
  color([0.45, 0.20, 0.55])
    translate([-sens_l / 2, -sens_w / 2, seat_z])
      cube([sens_l, sens_w, sens_t]);
  color([0.05, 0.05, 0.05])
    translate([sensor_chip_dx - 2.2, sensor_chip_dy - 1.2, seat_z - sens_chip_h])
      cube([4.4, 2.4, sens_chip_h]);
}

module mock_esp_flat(x0, yc, seat) {
  color([0.05, 0.35, 0.12])
    translate([x0, yc - esp_w / 2, seat])
      cube([esp_l, esp_w, esp_t]);
  color([0.75, 0.75, 0.78])
    translate([x0 - 1.35, yc - 4.6, seat + esp_t])
      cube([1.7, 9.2, usb_shell_h]);
}

module mock_esp_vert() {
  color([0.05, 0.35, 0.12])
    translate([-esp_w / 2, b_back_y, b_esp_z0])
      cube([esp_w, esp_t, esp_l]);
  color([0.75, 0.75, 0.78])
    translate([-4.6, b_back_y + esp_t - 0.05, b_esp_z0 + esp_l - 0.15])
      cube([9.2, usb_shell_h, 1.55]);
}

module preview_a() {
  color("steelblue") case_a();
  mock_sensor();
  mock_esp_flat(a_esp_x0, 0, a_esp_seat);
  color("orange") cover_on(a_h) cover_a();
}

module preview_b() {
  color("steelblue") case_b();
  mock_sensor();
  mock_esp_vert();
  color("orange") cover_on(b_h) cover_b();
}

module preview_c() {
  color("steelblue") case_c();
  mock_sensor();
  mock_esp_flat(c_esp_x0, c_esp_y0 + esp_w / 2, seat_z);
  color("orange") cover_on(c_h) cover_c();
}

module preview_section() {
  difference() {
    union() {
      color("steelblue") case_a();
      mock_sensor();
      mock_esp_flat(a_esp_x0, 0, a_esp_seat);
    }
    translate([-70, 0, -40]) cube([140, 70, 90]);
  }
}

module preview_assembly() {
  color("gainsboro")
    translate([0, 0, -lid_thickness])
      test_lid();
  preview_a();
}

// ---------------------------------------------------------------------------
report_fit();

if (part == "case_a") case_a();
else if (part == "case_b") case_b();
else if (part == "case_c") case_c();
else if (part == "cover_a") cover_a();
else if (part == "cover_b") cover_b();
else if (part == "cover_c") cover_c();
else if (part == "test_lid") test_lid();
else if (part == "preview_a") preview_a();
else if (part == "preview_b") preview_b();
else if (part == "preview_c") preview_c();
else if (part == "preview_a_section") preview_section();
else if (part == "preview_assembly") preview_assembly();
else if (part == "section_a")
  difference() { case_a(); translate([-80, 0, -40]) cube([160, 80, 90]); }
else if (part == "section_b")
  difference() { case_b(); translate([-80, 0, -40]) cube([160, 80, 90]); }
else if (part == "section_c")
  difference() { case_c(); translate([0, -80, -40]) cube([80, 160, 90]); }
else echo(str("Unknown part ", part));
