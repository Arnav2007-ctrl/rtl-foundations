// johnson.v -- 3-bit Johnson counter (COE328 Lab 4, rewritten in Verilog)
//
// Every rising clock edge (when en = 1) the bits shift one place,
// and the inverted last bit is fed back into the first:
//     q: 000 -> 001 -> 011 -> 111 -> 110 -> 100 -> 000 -> ...
// rst_n : active-low reset (0 = clear to 000 immediately, no clock needed)
// en    : 1 = advance on the clock edge, 0 = hold the current value
//
// YOUR JOB: fill in the always block. Work it out with Lesson 2 first.

module johnson (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    output reg  [2:0] q
);

    always @(posedge clk or negedge rst_n) begin
        // TODO 1: if rst_n is 0, clear q.
        //   Which assignment operator belongs in a clocked block? (Lesson 2D)

        // TODO 2: otherwise, if en is 1, update all three bits AT THE SAME EDGE:
        //   q[1] takes the old q[0], q[2] takes the old q[1],
        //   and q[0] takes the INVERTED old q[2].
        //   Why does the operator you picked in TODO 1 make "old" values work?

        // TODO 3: what happens when en is 0? Does it need its own line? (Lesson 2C)
    end

endmodule
