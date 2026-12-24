// tb_uart_tx.v -- YOUR testbench for uart_tx.v (Day 8, Build 5B)
// Lesson 5B in the lessons doc gives the plan. Aim: 200 random bytes, 2200 checks, 0 errors.
// Run with:            make TOP=uart_tx
// Quick smoke test:    make TOP=uart_tx TB=tb/tb_uart_tx_smoke.v
`timescale 1ns/1ps

module tb_uart_tx;

    localparam CPB = 8;      // clocks per bit: short, so the simulation is quick

    // ---- 1. SIGNALS ---------------------------------------------------------

    // ---- 2. DUT (set CLKS_PER_BIT to CPB) -----------------------------------
    // uart_tx #(.CLKS_PER_BIT(CPB)) dut ( ... );

    // ---- 3. CLOCK -----------------------------------------------------------

    // ---- 4. COUNTERS: checks, errors, seed, i, k ----------------------------

    // ---- 5. CHECKER TASK: check(expected_tx, expected_busy) -----------------

    // ---- 6. SEND TASK: send one byte and check all 10 bits of its frame -----

    initial begin
        $dumpfile("build/uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);

        // ---- 7. RESET -------------------------------------------------------

        // ---- 8. STIMULUS: 200 random bytes with random gaps -----------------

        // ---- 9. REPORT ------------------------------------------------------
        $finish;
    end

endmodule
