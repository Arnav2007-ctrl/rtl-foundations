// johnson.v -- 3-bit Johnson counter (COE328 Lab 4, rewritten in Verilog)
//
// Every rising clock edge (when en = 1) the bits shift one place,
// and the inverted last bit is fed back into the first:
//     q: 000 -> 001 -> 011 -> 111 -> 110 -> 100 -> 000 -> ...
// rst_n : active-low reset (0 = clear to 000 immediately, no clock needed)
// en    : 1 = advance on the clock edge, 0 = hold the current value

module johnson (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    output reg  [2:0] q
);

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n)      q <= 3'b000;   
        else if (en)     q <= { q[1:0], ~q[2]};   

    end

endmodule
