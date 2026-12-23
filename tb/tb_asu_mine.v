
`timescale 1ns/1ps

module tb_asu_mine;

    reg [3:0] x, y;
    reg sub;
    wire [3:0] s;
    wire cout, ovf;

    asu dut (.x(x), .y(y), .sub(sub), .s(s), .cout(cout), .ovf(ovf));

    integer i, j, k;
    integer checks = 0, errors = 0;
    integer xs, ys, true_result;      // signed versions of x and y, and the real answer
    reg [3:0] s_ref;
    reg cout_ref, ovf_ref;

    initial begin
        $dumpfile("build/asu.vcd");
        $dumpvars(0, tb_asu_mine);

        for (k = 0; k < 2; k = k + 1)              // sub: 2 values
            for (i = 0; i < 16; i = i + 1)          // x: how many 4-bit values?
                for (j = 0; j < 16; j = j + 1) begin

                 sub = k;
                 x = i;
                 y = j;

                 #10;

                 xs = (i > 7) ? i - 16 : i; 
                 ys = (j > 7) ? j - 16 : j;
                 true_result = sub ? (xs - ys) : (xs + ys);
                 ovf_ref = (true_result > 7) || (true_result < -8);
                 s_ref = true_result;
                 cout_ref = sub ? (i >= j) : ((i + j) > 15);

                 checks = checks + 1;                      // count this check

                 if (s !== s_ref || cout !== cout_ref || ovf !== ovf_ref) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("MISMATCH sub=%0d x=%0d y=%0d: got s=%b cout=%b ovf=%b, expected s=%b cout=%b ovf=%b",
                            sub, x, y, s, cout, ovf, s_ref, cout_ref, ovf_ref);
                 end

                end

        $display("%0d checks, %0d errors", checks, errors); 
        if (errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
        
        $finish;

    end

endmodule
