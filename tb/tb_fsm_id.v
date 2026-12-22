// tb_fsm_id.v -- testbench for fsm_id.v (Day 3, Build 3B)
// The clock, reset and stimulus are written for you. YOU write the reference model
// (sections 7a/7b). Lesson 3B explains each TODO.
`timescale 1ns/1ps
module tb_fsm_id;
    reg clk = 0, rst_n = 0, w = 0;
    wire [3:0] state, digit;
    fsm_id dut (.clk(clk), .rst_n(rst_n), .w(w), .state(state), .digit(digit));
    always #5 clk = ~clk;

    // ---- 7a. REFERENCE MODEL --------------------------------------------
    // The model doesn't copy the design's case statement. Instead it keeps a
    // position "pos" (0..8) in the visiting order and looks things up in two tables.
    reg [3:0] ORDER [0:8];   // ORDER[pos] = which state the FSM is in at that position
    reg [3:0] DIGIT [0:8];   // DIGIT[state] = the digit that state displays
    integer pos, checks = 0, errors = 0, cyc;
    reg [3:0] exp_state, exp_digit;
    initial begin
        ORDER[0] = 0; ORDER[1] = 1;   // TODO: ORDER[2]..ORDER[8] from the FSM #4 diagram
        DIGIT[0] = 5; DIGIT[1] = 0;   // TODO: DIGIT[2]..DIGIT[8] from the ID 500435429
    end
    // TODO: an always block on (posedge clk or negedge rst_n) that keeps pos in step:
    //       reset -> pos <= 0;  w == 1 -> pos <= (pos + 1) % 9;  otherwise pos holds.

    // ---- 7b. CHECKER ------------------------------------------------------
    task check(input [3:0] es, input [3:0] ed);
        begin
            checks = checks + 1;
            if (state !== es || digit !== ed) begin
                errors = errors + 1;
                if (errors <= 10) $display("MISMATCH cycle %0d: w=%b | got state=S%0d digit=%h, expected state=S%0d digit=%h", cyc, w, state, digit, es, ed);
            end
        end
    endtask

    // ---- 6. STIMULUS (written for you) -----------------------------------
    integer seed = 328;
    initial begin
        $dumpfile("build/fsm_id.vcd"); $dumpvars(0, tb_fsm_id);
        #12 rst_n = 1;
        for (cyc = 0; cyc < 200; cyc = cyc + 1) begin
            @(negedge clk) w = ($random(seed) % 4) != 0;   // advance ~75% of cycles
            if (cyc == 120) rst_n = 0;
            if (cyc == 121) rst_n = 1;
            @(posedge clk); #1;
            // TODO: call check(expected_state, expected_digit) using ORDER, DIGIT and pos.
            //       Careful: DIGIT is indexed by STATE, not by position.
        end
        // illegal state: force state to 12, expect digit E, then recovery to S0
        @(negedge clk) force dut.state = 4'd12;
        #1 cyc = 999; checks = checks + 1;
        if (digit !== 4'hE) begin errors = errors + 1; $display("MISMATCH illegal state: digit=%h, expected E", digit); end
        @(negedge clk) release dut.state;
        @(posedge clk); #1; pos = 0;
        checks = checks + 1;
        if (state !== 4'd0) begin errors = errors + 1; $display("MISMATCH recovery: state=S%0d, expected S0", state); end
        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
        $finish;
    end
endmodule
