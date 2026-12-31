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
    wire access = psel && penable;      
    wire wr = access && pwrite;          

    wire bad_addr = (paddr != CTRL) && (paddr != LOAD) && (paddr != COUNT) && (paddr != STATUS);
    assign pready  = 1'b1;   // we are always ready: no wait states
    assign pslverr = access && (bad_addr || (pwrite && paddr == COUNT));   

    // ---- Block 2: CTRL AND LOAD REGISTERS -----------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) begin
            en <= 0;  irq_en <= 0;  load <= 0;
        end else if (wr) begin
            case (paddr)
                CTRL: begin
                    en <= pwdata[0];
                    irq_en <= pwdata[1];
                end
                LOAD: begin
                    load <= pwdata;
                end
                default: ;
            endcase
        end
    end

    // ---- Block 3: THE COUNTER -----------------------------------------------
    wire expire = en && (count == 0);     // running, and just hit the end
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) count <= 0;
        else if (wr && (paddr == LOAD)) count <= pwdata;
        else if (expire) count <= load;
        else if (en) count <= count - 1;
        //   writing LOAD -> take pwdata | expire -> start again from load | en -> count down by 1
    end

    // ---- Block 4: THE TIMEOUT FLAG ------------------------------------------
    always @(posedge pclk or negedge presetn) begin
        if (!presetn) timeout <= 0;
        else if (expire) timeout <= 1;
        else if (wr && (paddr == STATUS) && (pwdata[0] == 1)) timeout <= 0;
    end

    // ---- Block 5: READS -----------------------------------------------------
    always @(*) begin
        case (paddr)
            CTRL:    prdata = {30'b0, irq_en, en};
            LOAD: prdata = load;
            COUNT: prdata = count;
            STATUS: prdata = {31'b0, timeout};
            default: prdata = 32'b0;
        endcase
    end

    assign irq = irq_en && timeout;      

endmodule
