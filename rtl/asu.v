// asu.v -- 4-bit Adder/Subtractor Unit (COE328 Lab 3, rewritten in Verilog)
//
// sub = 0 : s = x + y
// sub = 1 : s = x - y
// cout    : carry out of the 4-bit addition
// ovf     : signed (two's complement) overflow

module asu (
    input  wire [3:0] x,
    input  wire [3:0] y,
    input  wire       sub,
    output wire [3:0] s,
    output wire       cout,
    output wire       ovf
);
    wire [3:0] y_mod;
    assign y_mod = y ^ {4{sub}};

    assign {cout, s} = y_mod + x + sub;

    assign ovf = (x[3] == y_mod[3]) && (s[3] != x[3]);

endmodule
