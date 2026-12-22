// tb_fifo.v -- YOUR testbench for fifo.v (Day 4, Build 4B). Blank on purpose.
// Lesson 4B gives the plan; you write every section. Aim: 2000 random cycles, 0 errors.
// Run with:  make TOP=fifo
`timescale 1ns/1ps

module tb_fifo;

    // ---- 1. SIGNALS: reg for what you drive, wire for what you watch ------

    // ---- 2. DUT ------------------------------------------------------------

    // ---- 3. CLOCK ----------------------------------------------------------

    // ---- 4. REFERENCE MODEL: a queue (array + head/tail indexes + count) --

    // ---- 7. CHECKER TASK ---------------------------------------------------

    initial begin
        $dumpfile("build/fifo.vcd");
        $dumpvars(0, tb_fifo);

        // ---- 5. RESET ------------------------------------------------------

        // ---- 6. STIMULUS: random push / pop / din every cycle --------------
        //      drive at negedge, update the model at posedge, check #1 later

        // ---- 8. REPORT -----------------------------------------------------
        $finish;
    end

endmodule
