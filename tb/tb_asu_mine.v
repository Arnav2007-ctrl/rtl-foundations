// tb_asu_mine.v -- YOUR testbench for asu.v (Day 3, Build 3A)
// Goal: 512 checks, 0 errors, written by you, with a reference model that does NOT
// copy the design. Run with:   make TOP=asu TB=tb/tb_asu_mine.v
// Lesson 3A walks through every section below. Fill them in order.
`timescale 1ns/1ps

module tb_asu_mine;

    // ---- 1. SIGNALS -------------------------------------------------------
    // TODO: declare x, y (4-bit) and sub as reg (you drive them),
    //       s (4-bit), cout, ovf as wire (the DUT drives them).


    // ---- 2. DUT -----------------------------------------------------------
    // TODO: instantiate asu as "dut", connecting every port by name: .x(x), ...


    // ---- 3. CLOCK / 5. RESET ----------------------------------------------
    // asu is purely combinational: no clock and no reset needed. (Why not?)

    // ---- variables for loops and checking ---------------------------------
    integer i, j, k;
    integer checks = 0, errors = 0;
    integer xs, ys, true_result;      // signed versions of x and y, and the real answer
    reg [3:0] s_ref;
    reg       cout_ref, ovf_ref;

    initial begin
        $dumpfile("build/asu.vcd");
        $dumpvars(0, tb_asu_mine);

        // ---- 6. STIMULUS: every combination ------------------------------
        // TODO: three nested for-loops: k over sub (0..1), i over x (0..15), j over y (0..15).
        //       Inside: drive x, y, sub, then wait #10 so the logic settles.

                // ---- 7a. REFERENCE MODEL (independent of asu.v!) ---------
                // TODO: xs = i as a signed 4-bit value (0..7 stay, 8..15 become i-16). Same for ys.
                // TODO: true_result = sub ? (xs - ys) : (xs + ys);
                // TODO: ovf_ref = 1 when true_result doesn't fit in 4-bit signed (-8..7)
                // TODO: s_ref = true_result;   (Verilog keeps the low 4 bits for you)
                // TODO: cout_ref: for add, did i + j exceed 15? for subtract, is i >= j?

                // ---- 7b. CHECKER -----------------------------------------
                // TODO: checks = checks + 1;
                // TODO: if s, cout or ovf differ from the reference (use !==),
                //       count an error and $display a MISMATCH line (first 10 only).

        // ---- 8. REPORT ----------------------------------------------------
        // TODO: print "<checks> checks, <errors> errors"
        // TODO: print "RESULT: PASS" if errors == 0, else "RESULT: FAIL"
        $finish;
    end

endmodule
