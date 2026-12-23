// fsm_id.v -- Moore FSM that steps through the digits of a student ID
//             (COE328 Lab 5, state diagram FSM #4, rewritten in Verilog)
// Moore output: digits appear in ID order as the FSM visits its states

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
            S0: next = w ? S1 : S0;     
            S1: next = w ? S3 : S1;
            S2: next = w ? S4 : S2;
            S3: next = w ? S8 : S3;
            S4: next = w ? S0 : S4;
            S5: next = w ? S7 : S5;
            S6: next = w ? S5 : S6;
            S7: next = w ? S2 : S7;
            S8: next = w ? S6 : S8;
            default: next = S0;
        endcase
    end

    // ---- Block 2: STATE REGISTER (sequential) -----------------------------
    // TODO: always @(posedge clk or negedge rst_n): reset -> S0, otherwise state <= next

    always @(posedge clk or negedge rst_n)
        if (!rst_n) state <= S0;
        else        state <= next;

    // ---- Block 3: OUTPUT LOGIC (combinational, Moore = depends on state only)
    always @(*) begin
        case (state)
            S0: digit = 4'd5;           // done for you: S0 shows d1
            S1: digit = 4'd0;
            S2: digit = 4'd2;
            S3: digit = 4'd0;
            S4: digit = 4'd9;
            S5: digit = 4'd5;
            S6: digit = 4'd3;
            S7: digit = 4'd4;
            S8: digit = 4'd4;
            default: digit = 4'hE;
        endcase
    end

endmodule
