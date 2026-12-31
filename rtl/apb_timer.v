// apb_timer.v -- countdown timer with an APB register interface
//
// addr  name    what it does
// 0x00  CTRL    bit 0 = en (run), bit 1 = irq_en (allow the interrupt)
// 0x04  LOAD    start value. Writing it also restarts the count from there
// 0x08  COUNT   current value (read only: writing it is an error)
// 0x0C  STATUS  bit 0 = timeout. Write 1 to clear it
// Any other address is an error.

module apb_timer (
    input  wire        pclk,
    input  wire        presetn,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [7:0]  paddr,
    input  wire [31:0] pwdata,
    output reg  [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    output wire        irq
);
    localparam CTRL = 8'h00, LOAD = 8'h04, COUNT = 8'h08, STATUS = 8'h0C;

    reg        en, irq_en, timeout;
    reg [31:0] load, count;

    // ---- Block 1: BUS SIGNALS ---------------------------------------------
    // TODO 1: access is 1 in the ACCESS phase. Which two signals are both 1?
    wire access = 1'b0;      // replace
    // TODO 2: wr is 1 when this access is a write
    wire wr = 1'b0;          // replace

    wire bad_addr = (paddr != CTRL) && (paddr != LOAD) && (paddr != COUNT) && (paddr != STATUS);
    assign pready  = 1'b1;   // we are always ready: no wait states
    // TODO 3: error if, during an access, the address is bad OR it's a write to COUNT
    assign pslverr = 1'b0;   // replace

    // ---- Block 2: CTRL AND LOAD REGISTERS -----------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            en <= 0;  irq_en <= 0;  load <= 0;
        end else if (wr) begin
            case (paddr)
                // TODO 4: CTRL: bit 0 of pwdata goes to en, bit 1 goes to irq_en
                // TODO 5: LOAD: pwdata goes to load
                default: ;
            endcase
        end
    end

    // ---- Block 3: THE COUNTER -----------------------------------------------
    wire expire = en && (count == 0);     // running, and just hit the end
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) count <= 0;
        // TODO 6: strongest first:
        //   writing LOAD -> take pwdata | expire -> start again from load | en -> count down by 1
    end

    // ---- Block 4: THE TIMEOUT FLAG ------------------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) timeout <= 0;
        // TODO 7: expire -> 1 | writing STATUS with bit 0 = 1 -> 0
    end

    // ---- Block 5: READS -----------------------------------------------------
    always @(*) begin
        case (paddr)
            CTRL:    prdata = {30'b0, irq_en, en};
            // TODO 8: LOAD, COUNT and STATUS (STATUS: timeout in bit 0, zeros above it)
            default: prdata = 32'b0;
        endcase
    end

    // TODO 9: irq is 1 when there's a timeout and interrupts are allowed
    assign irq = 1'b0;       // replace

endmodule
