// tb_asu.v -- self-checking testbench for asu.v
// Tries every input combination (16 x 16 x 2 = 512 cases), compares the DUT
// against a reference model, and prints RESULT: PASS or RESULT: FAIL.
`timescale 1ns/1ps

module tb_asu;
    reg  [3:0] x, y;
    reg        sub;
    wire [3:0] s;
    wire       cout, ovf;

    // Device Under Test
    asu dut (.x(x), .y(y), .sub(sub), .s(s), .cout(cout), .ovf(ovf));

    // Reference model (what the answer SHOULD be)
    reg  [3:0] y_ref;
    reg  [4:0] sum_ref;
    reg        ovf_ref;
    integer    i, j, k, errors, checks;

    initial begin
        $dumpfile("build/asu.vcd");   // waveform file for GTKWave / Surfer
        $dumpvars(0, tb_asu);
        errors = 0; checks = 0;

        for (k = 0; k < 2; k = k + 1)
          for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1) begin
                x = i; y = j; sub = k;
                #10;                                   // let the logic settle
                y_ref   = sub ? ~y : y;
                sum_ref = x + y_ref + sub;
                ovf_ref = (x[3] == y_ref[3]) && (sum_ref[3] != x[3]);
                checks  = checks + 1;
                if ({cout, s} !== sum_ref || ovf !== ovf_ref) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("MISMATCH sub=%0d x=%0d y=%0d : got cout=%b s=%b ovf=%b, expected cout=%b s=%b ovf=%b",
                                 sub, x, y, cout, s, ovf, sum_ref[4], sum_ref[3:0], ovf_ref);
                end
            end

        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("RESULT: PASS");
        else             $display("RESULT: FAIL");
        $finish;
    end
endmodule
