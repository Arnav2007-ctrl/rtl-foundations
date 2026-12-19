// counter4.v -- 4-bit up counter with enable and parallel load
//               (COE328 notes 8, Figure 7.25, rewritten in Verilog)
//
// On each rising clock edge, in this priority order:
//   rst_n = 0 : q becomes 0 (immediately, no clock needed)
//   load  = 1 : q becomes d            (load a starting value)
//   en    = 1 : q becomes q + 1        (15 rolls over to 0)
//   otherwise : q holds its value
// max     : 1 whenever q is 15 (useful for chaining counters)
//
// YOUR JOB: the TODOs below. Work them out with Lesson 2E first.

module counter4 (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    input  wire       load,
    input  wire [3:0] d,
    output reg  [3:0] q,
    output wire       max
);

    always @(posedge clk or negedge rst_n) begin
        // TODO 1: reset, load and count, in the priority order listed above.
        //   Hint: one if / else if / else if chain. Which condition goes first,
        //   and why does the order matter when load and en are both 1?
        //   Does the roll-over from 15 to 0 need extra code? (Lesson 2E)
    end

    // TODO 2: max is combinational, not clocked. Which kind of statement
    //   from Lesson 1 describes it? Which operator compares q to 15?
    assign max = 1'b0;    // <-- replace

endmodule
