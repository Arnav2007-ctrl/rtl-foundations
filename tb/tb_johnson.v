// tb_johnson.v -- self-checking testbench for johnson.v
// Runs 60 clock cycles with en switching on and off, plus a reset in the
// middle, and checks q against a reference model after every edge.
`timescale 1ns/1ps

module tb_johnson;
    reg        clk = 0, rst_n = 0, en = 0;
    wire [2:0] q;
    reg  [2:0] q_ref;
    integer    cyc, errors = 0, checks = 0;

    johnson dut (.clk(clk), .rst_n(rst_n), .en(en), .q(q));

    always #5 clk = ~clk;                       // 10 ns clock period

    initial begin
        $dumpfile("build/johnson.vcd");
        $dumpvars(0, tb_johnson);
        q_ref = 3'b000;
        #12 rst_n = 1;                          // release reset between edges

        for (cyc = 0; cyc < 60; cyc = cyc + 1) begin
            en = (cyc % 7 != 3);                // pause every 7th cycle
            if (cyc == 30) begin                // reset in the middle of a run
                rst_n = 0; #1;
                q_ref = 3'b000;
                checks = checks + 1;
                if (q !== q_ref) begin
                    errors = errors + 1;
                    $display("MISMATCH async reset: q=%b expected %b", q, q_ref);
                end
                #3 rst_n = 1;
            end
            @(posedge clk); #1;                 // check just after the edge
            if (en) q_ref = {q_ref[1:0], ~q_ref[2]};
            checks = checks + 1;
            if (q !== q_ref) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("MISMATCH cycle %0d en=%b : got q=%b, expected q=%b", cyc, en, q, q_ref);
            end
        end

        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL");
        $finish;
    end
endmodule
