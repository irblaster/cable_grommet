/* [Render Mode] */
// Select which part to display/export
part_to_render = "print_plate"; // ["assembly", "print_plate", "barrel", "dome_nut", "lock_nut", "tpu_seal"]

/* [Knockout & Cable Dimensions (mm)] */
// Standard 1/2" electrical knockout is 7/8" (22.22mm); 21.4mm threads drop right in
knockout_thread_od = 21.4;
cable1_dia = 7.0;
cable2_dia = 3.0;

/* [3D Printing Tolerances] */
// Radial clearance between mating threads (0.25mm - 0.35mm works well for FDM)
thread_clearance = 0.30;
// Clearance around the TPU seal inside the gland body
seal_clearance = 0.25;

/* [Detail Level] */
$fn = 72;

// ==========================================
// INTERNAL DERIVED DIMENSIONS
// ==========================================
pitch = 2.0;                 // Coarse 45-degree pitch prints cleanly without supports
thread_depth = 1.1;

// Bore sizing for the two cables side-by-side
bore_total_width = cable1_dia + cable2_dia; // 10.0mm
seal_od = 14.6;              // Leaves ~2.3mm wall thickness around the 7mm cable
seal_height = 13.0;

// Upper gland collet dimensions
collet_id = seal_od + (seal_clearance * 2); // 15.1mm
collet_thread_od = 20.6;
collet_height = 14.0;
num_jaws = 12;

// Locknut & Barrel dimensions
// 29.0mm across corners = 25.1mm flat-to-flat wrench size (plenty of wall thickness!)
flange_dia = 29.0;
locknut_height = 5.5;
box_thread_len = 16.0;

// ==========================================
// RENDER CONTROLLER
// ==========================================
if (part_to_render == "assembly") {
    color("#2b2b2b") gland_barrel();
    color("#383838") translate([0, 0, -locknut_height]) lock_nut();
    color("#383838") translate([0, 0, -box_thread_len + 1.5]) mirror([0, 0, 1]) translate([0, 0, -locknut_height]) lock_nut();
    color("#1e90ff") translate([0, 0, 1.5]) tpu_seal();
    color("#2b2b2b") translate([0, 0, 6.5]) dome_nut();
}
else if (part_to_render == "print_plate") {
    translate([-22, -22, 0]) gland_barrel_printable();
    translate([22, -22, 0])  dome_nut();
    translate([-22, 22, 0])  lock_nut();
    translate([22, 22, 0])   lock_nut();
    translate([0, 0, 0])     tpu_seal();
}
else if (part_to_render == "barrel") {
    gland_barrel_printable();
}
else if (part_to_render == "lock_nut") {
    lock_nut();
}
else if (part_to_render == "dome_nut") {
    dome_nut();
}
else if (part_to_render == "tpu_seal") {
    tpu_seal();
}

// ==========================================
// PART 1: THREADED GLAND BARREL (Zero Overhangs)
// ==========================================
module gland_barrel() {
    difference() {
        union() {
            // 1. Lower threaded barrel (1/2" knockout threads)
            translate([0, 0, -box_thread_len])
                trapezoidal_thread(
                    od = knockout_thread_od,
                    h = box_thread_len,
                    pitch = pitch,
                    depth = thread_depth,
                    internal = false
                );

            // 2. Smooth 45-degree transition collar
            cylinder(d1 = knockout_thread_od, d2 = collet_thread_od, h = 1.2);

            // 3. Upper threaded barrel for the Dome Nut
            translate([0, 0, 1.2])
                trapezoidal_thread(
                    od = collet_thread_od,
                    h = collet_height - 4.0,
                    pitch = pitch,
                    depth = thread_depth,
                    internal = false
                );

            // 4. Tapered Compression Jaws (Clamping Fingers)
            translate([0, 0, 1.2 + collet_height - 4.0])
                cylinder(d1 = collet_thread_od - 1.2, d2 = collet_thread_od - 2.6, h = 4.0);
        }

        // Through-bore for the cables (lower section)
        translate([0, 0, -box_thread_len - 1])
            cylinder(d = bore_total_width + 1.8, h = box_thread_len + 2.5);

        // Counterbore pocket for the TPU sealing grommet
        translate([0, 0, 2.2])
            cylinder(d = collet_id, h = collet_height + 1);

        // Tapered internal seat at bottom of TPU pocket
        translate([0, 0, 0.2])
            cylinder(d1 = bore_total_width + 1.8, d2 = collet_id, h = 2.0);

        // Slits creating the flexible tightening jaws
        for (i = [0 : num_jaws - 1]) {
            rotate([0, 0, i * (360 / num_jaws)])
                translate([0, -0.45, 5.5])
                    cube([collet_thread_od, 0.9, collet_height]);
        }
    }
}

module gland_barrel_printable() {
    translate([0, 0, box_thread_len])
        gland_barrel();
}

// ==========================================
// PART 2: DOME COMPRESSION NUT (Upright, Support-Free)
// ==========================================
module dome_nut() {
    hex_corner_od = 28.5;          // 24.7mm flat-to-flat wrench size
    knurl_od = 24.6;               // Matches hex flats cleanly
    top_hole = bore_total_width + 1.6; // 11.6mm cable exit
    dome_lip_od = top_hole + 5.2;  // 16.8mm rounded top lip
    thread_bore_od = collet_thread_od + (thread_clearance * 2); // 21.2mm

    difference() {
        union() {
            // 1. Thick Hex Grip Base (Z = 0 to 7.5mm)
            cylinder(d = hex_corner_od, h = 7.5, $fn = 6);
            // Smooth chamfer transitioning hex corners into the knurled ring
            translate([0, 0, 7.5])
                cylinder(d1 = hex_corner_od, d2 = knurl_od, h = 1.2, $fn = 6);

            // 2. Knurled / Ribbed Grip Band (Z = 7.5 to 11.5mm)
            translate([0, 0, 7.5])
                cylinder(d = knurl_od, h = 4.0);
            for (i = [0 : 35]) {
                rotate([0, 0, i * 10])
                    translate([knurl_od / 2, 0, 7.5])
                        cylinder(d = 0.85, h = 4.0, $fn = 12);
            }

            // 3. Sculpted Rounded Dome Top (Z = 11.5 to 16.5mm)
            translate([0, 0, 11.5])
                rotate_extrude()
                    polygon([
                        [top_hole / 2, 0],
                        [knurl_od / 2, 0],
                        [knurl_od / 2 - 0.5, 1.8],
                        [knurl_od / 2 - 1.8, 3.4],
                        [dome_lip_od / 2, 5.0],
                        [top_hole / 2, 5.0]
                    ]);
        }

        // Internal threads matching upper collet (Z = 0 to 10.5mm)
        translate([0, 0, -0.5])
            trapezoidal_thread(
                od = thread_bore_od,
                h = 11.0,
                pitch = pitch,
                depth = thread_depth,
                internal = true
            );

        // Internal conical taper that squeezes the jaws inward (Z = 10.5 to 15.3mm)
        translate([0, 0, 10.5])
            cylinder(d1 = thread_bore_od, d2 = top_hole, h = 4.8);

        // Top cable pass-through hole
        translate([0, 0, 14.5])
            cylinder(d = top_hole, h = 2.5);
    }
}

// ==========================================
// PART 3: ELECTRICAL BOX LOCKNUT (Print 2x)
// ==========================================
module lock_nut() {
    difference() {
        union() {
            cylinder(d = flange_dia, h = locknut_height, $fn = 6);
            for (i = [0 : 23]) {
                rotate([0, 0, i * 15])
                    translate([knockout_thread_od/2 + 1.4, 0, locknut_height])
                        cylinder(d1 = 1.4, d2 = 0.2, h = 0.6, $fn = 12);
            }
        }
        translate([0, 0, -0.5])
            trapezoidal_thread(
                od = knockout_thread_od + (thread_clearance * 2),
                h = locknut_height + 1.0,
                pitch = pitch,
                depth = thread_depth,
                internal = true
            );
    }
}

// ==========================================
// PART 4: FLEXIBLE DUAL-CABLE SEAL (TPU 95A)
// ==========================================
module tpu_seal() {
    offset_1 = -(cable2_dia / 2) + 0.15;
    offset_2 =  (cable1_dia / 2) - 0.15;

    difference() {
        union() {
            cylinder(d1 = seal_od - 0.8, d2 = seal_od, h = 1.2);
            translate([0, 0, 1.2])
                cylinder(d = seal_od, h = seal_height - 2.4);
            translate([0, 0, seal_height - 1.2])
                cylinder(d1 = seal_od, d2 = seal_od - 0.8, h = 1.2);
        }

        // 7mm cable bore
        translate([offset_1, 0, -1])
            cylinder(d = cable1_dia + 0.2, h = seal_height + 2);

        // 3mm cable bore
        translate([offset_2, 0, -1])
            cylinder(d = cable2_dia + 0.2, h = seal_height + 2);

        // Bridge between the two bores
        translate([offset_1, -(cable2_dia * 0.45), -1])
            cube([offset_2 - offset_1, cable2_dia * 0.9, seal_height + 2]);

        // Side installation slit
        translate([0, 0, -1])
            cube([seal_od, 0.35, seal_height + 2]);
    }
}

// ==========================================
// HELPER: 3D-PRINTABLE TRAPEZOIDAL THREADS
// ==========================================
module trapezoidal_thread(od, h, pitch, depth, internal = false) {
    r_major = od / 2;
    r_minor = r_major - depth;
    turns = h / pitch;
    slices = round(turns * 48);

    intersection() {
        cylinder(r = r_major + 0.5, h = h);
        union() {
            cylinder(r = r_minor + 0.05, h = h);
            for (i = [0 : slices - 1]) {
                z0 = (i / slices) * h;
                z1 = ((i + 1) / slices) * h;
                a0 = (i / slices) * turns * 360;
                a1 = ((i + 1) / slices) * turns * 360;

                hull() {
                    translate([0, 0, z0]) rotate([0, 0, a0])
                        thread_tooth_segment(r_minor, r_major, pitch, internal);
                    translate([0, 0, z1]) rotate([0, 0, a1])
                        thread_tooth_segment(r_minor, r_major, pitch, internal);
                }
            }
        }
    }
}

module thread_tooth_segment(r_min, r_max, pitch, internal) {
    w_base = pitch * 0.65;
    w_tip  = pitch * 0.28;
    rotate([90, 0, 0])
        linear_extrude(height = 0.05, center = true)
            polygon([
                [r_min - 0.1, -w_base / 2],
                [r_max,       -w_tip / 2],
                [r_max,        w_tip / 2],
                [r_min - 0.1,  w_base / 2]
            ]);
}
