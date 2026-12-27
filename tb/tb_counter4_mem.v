`timescale 1ns / 1ps

module tb_counter4_mem;
    reg clk = 0, rst_n = 0, en = 0, load = 0;
    reg [3:0] d = 0;
    wire [3:0] q;
    wire max;

    counter4 dut(.clk(clk), .rst_n(rst_n), .en(en), .load(load), .d(d), .q(q), .max(max));

    always #5 clk = ~clk;

    integer errors = 0;
    reg [3:0] exp_q = 0;

    initial begin

        rst_n = 0;
        #1;
        @(posedge clk);
            exp_q = 0;


        for (integer i = 0; i < 500; i++) begin

            @(negedge clk);
                d = $random;
                rst_n = ($random % 16 != 0);   // rarely reset
                load  = ($random % 8  == 0);   // sometimes load
                en    = ($random % 4  != 0);   // mostly count
            #1;

            @(posedge clk);
                if (rst_n == 0) 
                    exp_q = 0;
                else if (load == 1) 
                    exp_q = d;
                else if (en == 1)
                    exp_q = exp_q + 1;
            #1;
            
            if (q !== exp_q) 
                errors = errors + 1;
            
            if (max !== (exp_q == 15))
                errors = errors + 1;
            
        end

        $display("%0d errors", errors);
        $finish;
    end
endmodule
            

