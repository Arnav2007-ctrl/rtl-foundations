// uart_tx.v -- UART transmitter: sends one byte down a single wire (8N1)
//
// Frame, one bit at a time:  start bit (0), d0, d1, ... d7 (LSB first), stop bit (1)
// The line sits at 1 when idle. Every bit lasts CLKS_PER_BIT clock cycles.
// Default: 50 MHz clock / 115200 baud = 434 clocks per bit.
//
// start = 1 for one clock while busy = 0  ->  data is saved and sent.
// start is ignored while busy = 1.

module uart_tx #(
    parameter CLKS_PER_BIT = 434
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    input  wire [7:0] data,
    output reg        tx,
    output wire       busy
);

    localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;

    reg [1:0]  state;
    reg [15:0] clk_cnt;    // counts clock cycles inside the current bit
    reg [2:0]  bit_idx;    // which data bit is being sent (0..7)
    reg [7:0]  shift;      // our saved copy of data

    // TODO 1: bit_done is 1 on the LAST clock of a bit.
    //         clk_cnt starts at 0, so which value is the last one?
    wire bit_done = 1'b0;   // <-- replace

    // ---- Block 1: BIT TIMER -----------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) clk_cnt <= 0;
        // TODO 2: back to 0 when IDLE, back to 0 when bit_done, otherwise count up by 1
    end

    // ---- Block 2: STATE MACHINE -------------------------------------------
    // Next-state logic and state register are in one clocked block here.
    // That's a common style. No assignment = stay in the same state.
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= IDLE;
            bit_idx <= 0;
            shift   <= 0;
        end else begin
            case (state)
                IDLE: begin
                    // TODO 3: if start: save data into shift, and go to START
                end
                START: begin
                    // TODO 4: when bit_done: set bit_idx to 0, and go to DATA
                end
                DATA: begin
                    // TODO 5: when bit_done: if that was bit 7, go to STOP.
                    //         Otherwise move bit_idx on to the next bit.
                end
                STOP: begin
                    // TODO 6: when bit_done: go back to IDLE
                end
            endcase
        end
    end

    // ---- Block 3: OUTPUT LOGIC (Moore) ------------------------------------
    always @(*) begin
        case (state)
            // TODO 7: START: what level is a start bit?
            // TODO 8: DATA:  which bit of shift goes on the wire right now?
            default: tx = 1'b1;     // IDLE and STOP are both 1
        endcase
    end

    // TODO 9: busy is 1 whenever we are not IDLE
    assign busy = 1'b0;     // <-- replace

endmodule
