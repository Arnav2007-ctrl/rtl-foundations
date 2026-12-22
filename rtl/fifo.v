// fifo.v -- synchronous FIFO (first in, first out), 8 entries x 8 bits
//
// push = 1 : write din into the FIFO on the clock edge (ignored when full)
// pop  = 1 : read the oldest entry into dout on the clock edge (ignored when empty)
// push and pop together are allowed: one goes in, one comes out.
// count = number of entries stored (0..8); full = (count == 8); empty = (count == 0)

module fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 8,
    parameter AW    = 3          // address width: 2**AW == DEPTH
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire             push,
    input  wire [WIDTH-1:0] din,
    input  wire             pop,
    output reg  [WIDTH-1:0] dout,
    output wire             full,
    output wire             empty,
    output reg  [AW:0]      count   // one bit wider than AW. Why? (Lesson 4)
);

    reg [WIDTH-1:0] mem [0:DEPTH-1];   // the storage: DEPTH words of WIDTH bits
    reg [AW-1:0]    wptr, rptr;        // write pointer, read pointer

    // TODO 1: do_push is 1 when a push is requested AND the FIFO isn't full.
    //         do_pop  is 1 when a pop  is requested AND the FIFO isn't empty.
    wire do_push = 1'b0;   // <-- replace
    wire do_pop  = 1'b0;   // <-- replace

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // TODO 2: reset both pointers, count and dout to 0
        end else begin
            // TODO 3: if do_push: store din at mem[wptr], then move wptr forward by 1
            // TODO 4: if do_pop:  copy mem[rptr] into dout, then move rptr forward by 1
            // TODO 5: update count. Think: push only? pop only? both? neither?
        end
    end

    // TODO 6: full and empty, from count
    assign full  = 1'b0;   // <-- replace
    assign empty = 1'b1;   // <-- replace

endmodule
