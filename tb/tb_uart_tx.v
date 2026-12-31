// tb_uart_tx.v -- YOUR testbench for uart_tx.v (Day 8, Build 5B)
// Lesson 5B in the lessons doc gives the plan. Aim: 200 random bytes, 2200 checks, 0 errors.
// Run with:            make TOP=uart_tx
// Quick smoke test:    make TOP=uart_tx TB=tb/tb_uart_tx_smoke.v
`timescale 1ns/1ps

module tb_uart_tx;

    localparam CPB = 8;      // clocks per bit: short, so the simulation is quick

    // ---- 1. SIGNALS ---------------------------------------------------------
    reg clk = 0, rst_n = 0, start = 0;
    reg [7:0] data = 0;

    wire tx, busy;

    // ---- 2. DUT (set CLKS_PER_BIT to CPB) -----------------------------------
    uart_tx #(.CLKS_PER_BIT(CPB)) dut (.clk(clk), .rst_n(rst_n), .start(start), .data(data), .tx(tx), .busy(busy));


    // ---- 3. CLOCK -----------------------------------------------------------
    always #5 clk = ~clk;

    // ---- 4. COUNTERS: checks, errors, seed, i, k ----------------------------
    integer checks = 0, errors = 0, seed = 7, i = 0, k = 0;
    reg [7:0] b;

    // ---- 5. CHECKER TASK: check(expected_tx, expected_busy) -----------------

    task check(input exp_tx, input exp_busy);
        begin 
            checks++;
            if (tx !== exp_tx || busy !== exp_busy) begin
                errors++;
                if (errors <= 10) begin
                    $display("MISMATCH: tx = %b, busy = %b. expected tx = %b, busy = %b", tx, busy, exp_tx, exp_busy);
                    $display("Byte: %0d. Bit: %0d", k, i);
                end
            end
        end
    endtask

    // ---- 6. SEND TASK: send one byte and check all 10 bits of its frame -----

    task send(input [7:0] value);
        reg[9:0] frame;
        begin
            frame = {1'b1, value, 1'b0};
            data = value;
            start = 1;
            @(negedge clk);
                start = 0;
                data = $urandom(seed);

            repeat (CPB/2) @(negedge clk); //move to middle of start bit

            for (i = 0; i < 10; i++) begin
                check(frame[i], 1);

                if (i == 4) begin
                    start = 1;
                    data = $urandom(seed);
                end

                @(negedge clk);
                    start = 0;
                    repeat(CPB - 1) @(negedge clk);
            end

            check(1, 0);
        end
    endtask

    initial begin
        $dumpfile("build/uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);

        // ---- 7. RESET -------------------------------------------------------
        #12 rst_n = 1;
        @(negedge clk);

        // ---- 8. STIMULUS: 200 random bytes with random gaps -----------------

        for (k = 0; k < 200; k = k + 1) begin
            b = $urandom(seed);
            send(b);
            repeat ($urandom(seed) % 5) @(negedge clk);
        end

        // ---- 9. REPORT ------------------------------------------------------
        $display("Checks: %0d, Errors: %0d", checks, errors);

        if (errors == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");
            
        $finish;
    end

endmodule
