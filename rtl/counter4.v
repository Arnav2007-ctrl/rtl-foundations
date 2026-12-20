// counter4.v -- 4-bit up counter with enable and parallel load
//               (COE328 notes 8, Figure 7.25, rewritten in Verilog)
//
// On each rising clock edge, in this priority order:
//   rst_n = 0 : q becomes 0 (immediately, no clock needed)
//   load  = 1 : q becomes d            (load a starting value)
//   en    = 1 : q becomes q + 1        (15 rolls over to 0)
//   otherwise : q holds its value
// max     : 1 whenever q is 15 (useful for chaining counters)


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

        if (!rst_n)       q <= 4'b0000;
        else if (load)     q <= d;
        else if (en)     q <= q + 1;
        
end

    assign max = (q == 4'b1111);

endmodule
