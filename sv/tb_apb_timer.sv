// tb_apb_timer.sv -- class-based testbench for apb_timer.v (Project 2)
// Runs on EDA Playground with Siemens Questa:
//   left pane  = this file          right pane = rtl/apb_timer.v
//
//   generator --(mailbox)--> driver --> [ apb_timer ] --> monitor --(mailbox)--> scoreboard

`timescale 1ns/1ps

// ---- THE WIRES: an interface bundles them under one name (provided) ----------
interface apb_if;
  logic        pclk = 0;
  logic        presetn = 0, psel = 0, penable = 0, pwrite = 0;
  logic [7:0]  paddr = 0;
  logic [31:0] pwdata = 0;
  logic [31:0] prdata;
  logic        pready, pslverr, irq;
endinterface

// ---- 1. TRANSACTION: one read or write ------------------------------------
class apb_txn;
  // TODO 1: four rand fields: write (1 bit), addr (8 bits), data (32 bits), gap (int)
  rand bit write, gap;
  rand bit [7:0] addr;
  rand bit [31:0] data;

  // TODO 2: three constraints
  //   addr_c: addr uses dist: 00 and 04 := 20 each, 08 and 0C := 25 each, 40 := 10 (a bad address)
  //   data_c: data is under 12, so the timer runs out quickly
  //   gap_c:  gap is 0 to 4 (idle clocks after the transfer)

  constraint addr_c { addr dist { 8'h00 := 20, 8'h04 := 20, 8'h08 := 25, 8'h0C := 25, 8'h40 := 10}; }

  // TODO 3: a print() function that shows all four fields

endclass

// A photo of every wire at one clock edge (provided)
class snapshot;
  logic        psel, penable, pwrite, pslverr, irq;
  logic [7:0]  paddr;
  logic [31:0] pwdata, prdata;
endclass

// ---- 2. GENERATOR: makes n random transactions ------------------------------
class generator;
  mailbox #(apb_txn) out;
  function new(mailbox #(apb_txn) out); this.out = out; endfunction
  task run(int n);
    apb_txn t;
    repeat (n) begin
      // TODO 4: make a new object, randomize it (check that it worked), then put it in the mailbox:
      //         out.put(t);
    end
  endtask
endclass

// ---- 3. DRIVER: puts each transaction on the wires --------------------------
class driver;
  virtual apb_if vif;
  mailbox #(apb_txn) in;
  function new(virtual apb_if vif, mailbox #(apb_txn) in); this.vif = vif; this.in = in; endfunction
  task run(int n);
    apb_txn t;
    repeat (n) begin
      in.get(t);
      // TODO 5: SETUP phase, at a falling edge. Every wire needs "vif." in front: vif.psel = ...

      // TODO 6: ACCESS phase, one falling edge later: which one signal changes?

      // TODO 7: one falling edge later, finish: psel and penable back to 0

      // TODO 8: wait t.gap falling edges before the next one (repeat)
    end
  endtask
endclass

// ---- 4. MONITOR: takes a snapshot of the wires every clock --------------------
class monitor;
  virtual apb_if vif;
  mailbox #(snapshot) out;
  function new(virtual apb_if vif, mailbox #(snapshot) out); this.vif = vif; this.out = out; endfunction
  task run();
    snapshot s;
    forever begin
      @(posedge vif.pclk);
      if (vif.presetn) begin
        s = new();
        // TODO 9: copy all eight wires into the snapshot: s.psel = vif.psel; ...

        out.put(s);
      end
    end
  endtask
endclass

// ---- 5. SCOREBOARD: compares every snapshot with a model of the timer ---------
class scoreboard;
  mailbox #(snapshot) in;
  int checks = 0, errors = 0;
  bit en, irq_en, timeout;
  bit [31:0] load, count;
  function new(mailbox #(snapshot) in); this.in = in; endfunction
  function void compare(string what, logic [31:0] got, logic [31:0] want);
    checks++;
    if (got !== want) begin
      errors++;
      if (errors <= 10) $display("MISMATCH at %0t: %s is %0d, expected %0d", $time, what, got, want);
    end
  endfunction
  function bit [31:0] exp_read(bit [7:0] addr);
    case (addr)
      8'h00: return {30'b0, irq_en, en};
      8'h04: return load;
      8'h08: return count;
      8'h0C: return {31'b0, timeout};
      default: return 0;
    endcase
  endfunction
  task run();
    snapshot s;
    bit access, wr, bad, expire;
    forever begin
      in.get(s);
      access = s.psel && s.penable;
      wr     = access && s.pwrite;
      bad    = !(s.paddr inside {8'h00, 8'h04, 8'h08, 8'h0C}) || (s.pwrite && s.paddr == 8'h08);
      // TODO 10: three calls to compare(name, what you got, what you expect):
      //   always:                 irq
      //   during an access:       pslverr
      //   during a read access:   prdata (exp_read(s.paddr) gives the expected value)

      // update the model: same rules as the timer, but with = because this is test code
      expire = en && count == 0;
      // TODO 11: count   (writing LOAD, then expire, then en)
      // TODO 12: timeout (expire, then writing STATUS with bit 0 = 1)
      // TODO 13 (must come last): en and irq_en (writing CTRL), and load (writing LOAD)
    end
  endtask
endclass

// ---- 6. TOP: connects everything (provided) ----------------------------------
module tb_top;
  apb_if bus ();
  always #5 bus.pclk = ~bus.pclk;
  apb_timer dut (.pclk(bus.pclk), .presetn(bus.presetn), .psel(bus.psel), .penable(bus.penable), .pwrite(bus.pwrite),
                 .paddr(bus.paddr), .pwdata(bus.pwdata), .prdata(bus.prdata), .pready(bus.pready),
                 .pslverr(bus.pslverr), .irq(bus.irq));
  mailbox #(apb_txn)  gen2drv;
  mailbox #(snapshot) mon2scb;
  localparam N = 2000;
  generator gen; driver drv; monitor mon; scoreboard scb;
  initial begin
    gen2drv = new(); mon2scb = new();
    gen = new(gen2drv); drv = new(bus, gen2drv); mon = new(bus, mon2scb); scb = new(mon2scb);
    repeat (2) @(negedge bus.pclk);
    bus.presetn = 1;
    fork
      mon.run();
      scb.run();
    join_none
    gen.run(N);
    drv.run(N);
    repeat (3) @(negedge bus.pclk);
    $display("%0d transfers, %0d checks, %0d errors", N, scb.checks, scb.errors);
    if (scb.checks == 0) $display("RESULT: NOTHING CHECKED YET");
    else if (scb.errors == 0) $display("RESULT: PASS"); else $display("RESULT: FAIL");
    $finish;
  end
endmodule
