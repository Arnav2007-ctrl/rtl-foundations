class fifo_txn;
  rand bit [7:0] din;
  rand bit push, pop;
  
  int p_push = 50, p_pop = 50;
  
  constraint push_odds { push dist {1 := p_push, 0 := 100 - p_push}; }

  constraint pop_odds { pop dist {1 := p_pop, 0 := 100 - p_pop}; }
  

    function void print();
      $display("push=%b, pop=%b, din = %h", push, pop, din);
    endfunction
  
endclass

module tb_fifo_sv;
  logic clk = 0, rst_n = 0, push = 0, pop = 0;
  logic [7:0] din = 0, dout, exp_dout = 0;
  logic full, empty;
  logic [3:0] count;

  fifo dut (.clk(clk), .rst_n(rst_n), .push(push), .pop(pop), .din(din),
            .full(full), .empty(empty), .dout(dout), .count(count));

  always #5 clk = ~clk;

  logic [7:0] q[$];                       // the reference model
  int checks = 0, errors = 0;
  logic acc_push, acc_pop;
  fifo_txn t;

  initial begin
    t = new();
    #12 rst_n = 1;

    for (int cyc = 0; cyc < 2000; cyc++) begin
      if (cyc % 300 == 0)   begin t.p_push = 80; t.p_pop = 20; end
      if (cyc % 300 == 100) begin t.p_push = 20; t.p_pop = 80; end
      if (cyc % 300 == 200) begin t.p_push = 50; t.p_pop = 50; end

      // SEND
      @(negedge clk);
      if (!t.randomize()) $display("randomize failed");   
      push = t.push;  pop = t.pop;  din = t.din;

      acc_push = push && (q.size() < 8);    
      acc_pop  = pop  && (q.size() > 0);    

      // PREDICT
      @(posedge clk);
      if (acc_pop)  exp_dout = q.pop_front();    
      if (acc_push) q.push_back(din);               

      // WAIT, COMPARE
      #1;
      checks++;
      if (dout !== exp_dout || count !== q.size() ||
          full !== (q.size() == 8) || empty !== (q.size() == 0)) errors++;
    end

    $display("%0d checks, %0d errors", checks, errors);
    $finish;
  end
endmodule