// tb_uart_tx_smoke.v -- quick smoke test for uart_tx.v (provided for you)
// Sends ONE byte (8'h4B) and samples tx in the middle of every bit.
// This is not a full testbench: you write that next session.
`timescale 1ns/1ps

module tb_uart_tx;
    localparam CPB = 8;              // 8 clocks per bit, so the simulation is short
    reg        clk = 0, rst_n = 0, start = 0;
    reg  [7:0] data = 0;
    wire       tx, busy;
    integer    i, errors = 0;
    reg  [9:0] frame;                // stop, d7..d0, start
    reg  [9:0] expected;

    uart_tx #(.CLKS_PER_BIT(CPB)) dut (.clk(clk), .rst_n(rst_n), .start(start),
                                       .data(data), .tx(tx), .busy(busy));
    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);
        #12 rst_n = 1;
        @(negedge clk);
        if (tx !== 1'b1)   begin errors = errors + 1; $display("MISMATCH idle: tx=%b, expected 1", tx); end
        if (busy !== 1'b0) begin errors = errors + 1; $display("MISMATCH idle: busy=%b, expected 0", busy); end

        data = 8'h4B; start = 1;     // ask for one byte
        @(negedge clk);
        start = 0; data = 8'hFF;     // change data straight away: the design must have saved it

        expected = {1'b1, 8'h4B, 1'b0};
        repeat (CPB/2) @(negedge clk);          // move to the middle of the start bit
        for (i = 0; i < 10; i = i + 1) begin
            frame[i] = tx;
            if (tx !== expected[i]) begin
                errors = errors + 1;
                $display("MISMATCH bit %0d of the frame: tx=%b, expected %b", i, tx, expected[i]);
            end
            repeat (CPB) @(negedge clk);
        end
        if (busy !== 1'b0) begin errors = errors + 1; $display("MISMATCH after stop bit: busy=%b, expected 0", busy); end

        $display("sent 4B, line showed: start=%b data(LSB first)=%b%b%b%b%b%b%b%b stop=%b", frame[0],
                 frame[1], frame[2], frame[3], frame[4], frame[5], frame[6], frame[7], frame[8], frame[9]);
        $display("13 checks, %0d errors", errors);
        if (errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
        $finish;
    end
endmodule
