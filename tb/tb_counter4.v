// tb_counter4.v -- self-checking testbench for counter4.v
// 300 clock cycles of random en / load / d values plus two resets,
// checking q and max against a reference model after every edge.
`timescale 1ns/1ps

module tb_counter4;
    reg        clk = 0, rst_n = 0, en = 0, load = 0;
    reg  [3:0] d = 0;
    wire [3:0] q;
    wire       max;
    reg  [3:0] q_ref;
    integer    cyc, errors = 0, checks = 0, seed = 328;

    counter4 dut (.clk(clk), .rst_n(rst_n), .en(en), .load(load), .d(d), .q(q), .max(max));

    always #5 clk = ~clk;

    task check(input [255:0] what);
        begin
            checks = checks + 1;
            if (q !== q_ref || max !== (q_ref == 4'd15)) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("MISMATCH %0s cycle %0d: en=%b load=%b d=%0d | got q=%0d max=%b, expected q=%0d max=%b",
                             what, cyc, en, load, d, q, max, q_ref, (q_ref == 4'd15));
            end
        end
    endtask

    initial begin
        $dumpfile("build/counter4.vcd");
        $dumpvars(0, tb_counter4);
        q_ref = 0;
        #12 rst_n = 1;

        for (cyc = 0; cyc < 300; cyc = cyc + 1) begin
            en   = ($random(seed) % 4) != 0;    // counting most of the time
            load = ($random(seed) % 10) == 0;   // load about 1 cycle in 10
            d    = $random(seed);
            if (cyc == 120 || cyc == 250) begin // two resets mid-run
                rst_n = 0; #1; q_ref = 0; check("reset");
                #3 rst_n = 1;
            end
            @(posedge clk); #1;
            if (load)    q_ref = d;
            else if (en) q_ref = q_ref + 1;
            check("edge");
        end

        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL");
        $finish;
    end
endmodule
