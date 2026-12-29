`timescale 1ns / 1ps

module tb_counter4_mem2;

    reg clk = 0, rst_n = 0, en = 0, load = 0;
    reg [3:0] d = 0;

    wire [3:0] q;
    wire max;

    counter4 dut(.clk(clk), .rst_n(rst_n), .en(en), .load(load), .d(d), .q(q), .max(max));

    always #5 clk = ~clk;

    integer errors = 0, hit15 = 0;
    reg [3:0] exp_q = 0;

    initial begin
        
        rst_n = 0;
        @(posedge clk);
            exp_q = 0;

        for (int i = 0; i < 500; i++) begin

            @(negedge clk);
                rst_n = ($random % 16 != 0);
                d = $random;
                load = ($random % 8 == 0);
                en = ($random % 4 != 0);

            @(posedge clk);
                if (rst_n == 0)
                    exp_q = 0;
                else if (load == 1)
                    exp_q = d;
                else if (en != 0)
                    exp_q++;
            #1;

            if (q !== exp_q) 
                errors++;
            
            if (max !== (exp_q == 15))
                errors++;

            if (exp_q == 15)
                hit15++;
        end

        $display("Errors: %0d", errors);
        $display("Hit 15 this many times: %0d", hit15);
        $finish;
    end
endmodule


        
                

