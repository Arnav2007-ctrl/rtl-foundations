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
    output reg  [AW:0]      count   
);

    reg [WIDTH-1:0] mem [0:DEPTH-1];   // the storage: DEPTH words of WIDTH bits
    reg [AW-1:0]    wptr, rptr;        // write pointer, read pointer

    wire do_push = push && !full;   
    wire do_pop  = pop && !empty;   

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            wptr <= 0;
            rptr <= 0;
            count <= 0;
            dout <= 0;
        end else begin

        if (do_push) begin
            mem[wptr] <= din;
            wptr <= wptr + 1;
        end 

        if (do_pop) begin 
            dout <= mem[rptr];
            rptr <= rptr + 1;
        end 
        
        count <= count + do_push - do_pop;

        end
    end

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

endmodule
