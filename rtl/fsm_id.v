// fsm_id.v -- Moore FSM that steps through the digits of a student ID
//             (COE328 Lab 5, state diagram FSM #4, rewritten in Verilog)
//
// Each clock edge: w = 1 -> move to the next state, w = 0 -> stay.
// FSM #4 order:  S0 -> S1 -> S3 -> S8 -> S6 -> S5 -> S7 -> S2 -> S4 -> S0 ...
// Moore output: state Si displays digit d(i+1) of the ID.
// ID used: the lab manual's example 500435429 (d1..d9 = 5 0 0 4 3 5 4 2 9).
// Illegal state codes (9..15): show E and go back to S0 on the next edge.

module fsm_id (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       w,
    output reg  [3:0] state,
    output reg  [3:0] digit
);

    localparam S0 = 4'd0, S1 = 4'd1, S2 = 4'd2, S3 = 4'd3, S4 = 4'd4,
               S5 = 4'd5, S6 = 4'd6, S7 = 4'd7, S8 = 4'd8;

    reg [3:0] next;   // next-state logic output (combinational)

    // ---- Block 1: NEXT-STATE LOGIC (combinational) ------------------------
    always @(*) begin
        case (state)
            S0: next = w ? S1 : S0;     // done for you: the pattern for every state
            // TODO: one line per remaining state, following the FSM #4 order
            // TODO: default: what should an illegal state go to?
        endcase
    end

    // ---- Block 2: STATE REGISTER (sequential) -----------------------------
    // TODO: always @(posedge clk or negedge rst_n): reset -> S0, otherwise state <= next


    // ---- Block 3: OUTPUT LOGIC (combinational, Moore = depends on state only)
    always @(*) begin
        case (state)
            S0: digit = 4'd5;           // done for you: S0 shows d1
            // TODO: S1..S8 (state Si shows digit d(i+1))
            // TODO: default: 4'hE
        endcase
    end

endmodule
