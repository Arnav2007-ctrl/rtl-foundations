// tb_apb_timer_smoke.v -- quick test for apb_timer.v (provided)
// Run with:  make TOP=apb_timer TB=tb/tb_apb_timer_smoke.v
`timescale 1ns/1ps
module tb_apb_timer_smoke;
    reg pclk = 0, presetn = 0, psel = 0, penable = 0, pwrite = 0;
    reg  [7:0]  paddr = 0;
    reg  [31:0] pwdata = 0, rd;
    wire [31:0] prdata;
    wire pready, pslverr, irq;
    reg  err;
    integer checks = 0, errors = 0;

    apb_timer dut (.pclk(pclk), .presetn(presetn), .psel(psel), .penable(penable), .pwrite(pwrite),
                   .paddr(paddr), .pwdata(pwdata), .prdata(prdata), .pready(pready),
                   .pslverr(pslverr), .irq(irq));
    always #5 pclk = ~pclk;

    task apb(input w, input [7:0] a, input [31:0] d);
        begin
            @(negedge pclk); psel = 1; penable = 0; pwrite = w; paddr = a; pwdata = d;  // SETUP
            @(negedge pclk); penable = 1;                                               // ACCESS
            #4 rd = prdata; err = pslverr;                     // look just before the edge
            @(posedge pclk); #1 psel = 0; penable = 0; pwrite = 0;
        end
    endtask
    task expect_eq(input [31:0] got, input [31:0] want, input [8*28:1] name);
        begin
            checks = checks + 1;
            if (got !== want) begin
                errors = errors + 1;
                $display("MISMATCH %0s: got %0d, expected %0d", name, got, want);
            end
        end
    endtask

    initial begin
        $dumpfile("build/apb_timer.vcd"); $dumpvars(0, tb_apb_timer_smoke);
        #12 presetn = 1;
        apb(0, 8'h00, 0);  expect_eq(rd, 0, "CTRL after reset");
        apb(1, 8'h04, 5);  expect_eq(err, 0, "no error writing LOAD");
        apb(0, 8'h04, 0);  expect_eq(rd, 5, "LOAD reads back");
        apb(0, 8'h08, 0);  expect_eq(rd, 5, "COUNT follows LOAD");
        apb(1, 8'h08, 9);  expect_eq(err, 1, "error writing COUNT");
        apb(0, 8'h40, 0);  expect_eq(err, 1, "error at bad address");
        apb(1, 8'h00, 3);                                     // run, interrupts on
        expect_eq(irq, 0, "irq before timeout");
        repeat (5) @(posedge pclk); #1 expect_eq(irq, 0, "irq still low at 0");
        @(posedge pclk); #1 expect_eq(irq, 1, "irq after timeout");
        apb(1, 8'h00, 2);                                     // stop
        apb(0, 8'h0C, 0);  expect_eq(rd, 1, "STATUS shows timeout");
        apb(1, 8'h0C, 1);
        apb(0, 8'h0C, 0);  expect_eq(rd, 0, "STATUS cleared");
        expect_eq(irq, 0, "irq cleared");
        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
        $finish;
    end
endmodule
