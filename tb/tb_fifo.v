// tb_fifo.v -- YOUR testbench for fifo.v (Day 4, Build 4B). Blank on purpose.
// Lesson 4B gives the plan; you write every section. Aim: 2000 random cycles, 0 errors.
// Run with:  make TOP=fifo

`timescale 1ns/1ps

module tb_fifo;

    // ---- 1. SIGNALS: reg for what you drive, wire for what you watch ------
    reg clk = 0, rst_n = 0, push = 0, pop = 0;
    reg [7:0] din = 0;

    wire full, empty;
    wire [7:0] dout;
    wire [3:0] count;

    // ---- 2. DUT ------------------------------------------------------------

    fifo dut (.clk(clk), .rst_n(rst_n), .push(push), .pop(pop), .din(din), .full(full), .empty(empty), .dout(dout), .count(count));

    // ---- 3. CLOCK ----------------------------------------------------------

    always #5 clk = ~clk;

    // ---- 4. REFERENCE MODEL: a queue (array + head/tail indexes + count) --

    reg [7:0] q[0:2047];
    integer head = 0, tail = 0, n = 0;
    reg [7:0] exp_dout = 0;
    integer checks = 0, errors = 0, cyc;
    integer seed = 22;
    integer p_push = 50, p_pop = 50;
    reg acc_push, acc_pop;

    // ---- 7. CHECKER TASK ---------------------------------------------------

    task check;
        begin
            checks = checks + 1;
            if (count !== n || full !== (n == 8) || empty !== (n == 0) || dout !== exp_dout) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("MISMATCH cycle %0d: push=%b pop=%b din=%h | got dout=%h count=%0d full=%b empty=%b, expected dout=%h count=%0d",
                        cyc, push, pop, din, dout, count, full, empty, exp_dout, n);
            end
        end
    endtask

    initial begin
    
        $dumpfile("build/fifo.vcd");
        $dumpvars(0, tb_fifo);

        // ---- 5. RESET ------------------------------------------------------
        #12 rst_n = 1;

        // ---- 6. STIMULUS: random push / pop / din every cycle --------------
        //      drive at negedge, update the model at posedge, check #1 later

        for (cyc = 0; cyc < 2000; cyc = cyc + 1) begin

            if (cyc % 300 == 0)   begin p_push = 80; p_pop = 20; end   // mostly pushes
            if (cyc % 300 == 100) begin p_push = 20; p_pop = 80; end   // mostly pops
            if (cyc % 300 == 200) begin p_push = 50; p_pop = 50; end   // mixed

            // A. Pick random inputs, half a cycle before the clock edge
            @(negedge clk);
            push = ($urandom(seed) % 100) < p_push;
            pop  = ($urandom(seed) % 100) < p_pop;
            din  = $urandom(seed);

            // B. Will the FIFO accept them? Decide now, before the edge
            acc_push = push && (n < 8);
            acc_pop  = pop  && (n > 0);

            // C. The clock edge: the FIFO updates, so update the model too
            @(posedge clk);
            if (acc_pop)  begin  exp_dout = q[head];  head = head + 1;  n = n - 1;  end
            if (acc_push) begin  q[tail] = din;       tail = tail + 1;  n = n + 1;  end

            // D. Let it settle, then compare
            #1 check;

        end

        // ---- 8. REPORT -----------------------------------------------------

        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");

        $finish;
    end

endmodule
