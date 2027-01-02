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

  rand bit write;
  rand int gap;
  rand bit [7:0] addr;
  rand bit [31:0] data;

  constraint addr_c { addr dist { 8'h00 := 20, 8'h04 := 20, 8'h08 := 25, 8'h0C := 25, 8'h40 := 10}; }
  constraint data_c { data < 12; }
  constraint gap_c { gap >= 0; gap <= 4; }

  function void print();
    $display("write = %b, gap = %0d, addr = %h, data = %0d", write, gap, addr, data);
  endfunction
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
      t = new();
      if (!t.randomize()) $display("randomize failed");
      out.put(t);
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

      @(negedge vif.pclk);
      vif.psel    = 1;
      vif.penable = 0;
      vif.pwrite  = t.write;
      vif.paddr   = t.addr;
      vif.pwdata  = t.data;

      @(negedge vif.pclk);
      vif.penable = 1;

      @(negedge vif.pclk);
      vif.psel = 0;
      vif.penable = 0;
      repeat (t.gap) @(negedge vif.pclk);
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

        s.psel = vif.psel;
        s.penable = vif.penable;
        s.pwrite = vif.pwrite;
        s.paddr = vif.paddr;
        s.pwdata = vif.pwdata;
        s.prdata = vif.prdata;
        s.pslverr = vif.pslverr;
        s.irq = vif.irq;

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

      compare("irq", s.irq, irq_en && timeout);
      if (access) compare("pslverr", s.pslverr, bad);
      if (access && !s.pwrite) compare("prdata", s.prdata, exp_read(s.paddr));
      // update the model: same rules as the timer, but with = because this is test code
      
      expire = en && count == 0;
      if (wr && s.paddr == 8'h04) count = s.pwdata;
      else if (expire) count = load;
      else if (en) count--;

      if 
      else if (expire) timeout = 1;
      else if (wr && (s.paddr == 8'h0C) && (s.pwdata[0] == 1)) timeout = 0;

      if (wr) begin
            case (s.paddr)
                8'h00: begin
                    en = s.pwdata[0];
                    irq_en = s.pwdata[1];
                end
                8'h04: begin
                    load = s.pwdata;
                end
                default: ;
            endcase
        end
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
