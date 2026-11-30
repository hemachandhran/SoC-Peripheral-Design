/*
--------------------------------------------------------------------------------
Exercise 9: AXI4-Lite Based DRAM Controller

Description:
Design an AXI4-Lite-style controller to interface with a 32 KB
behavioral DRAM memory model. The controller manages read and write
transactions between an AXI master and the memory array.

Features:
- 32 KB memory (8192 words x 32 bits)
- Independent write address and data channel buffering
- Byte-enabled writes using WSTRB
- Synchronous memory read and write operations
- FSM-based controller with read data capture
- Stable read and write responses under backpressure
- One active memory transaction at a time
- Address range and word alignment checks

Memory Interface:
- 13-bit word address
- 32-bit data width
- 4-bit write strobe

Note:
This is a behavioral memory model. DRAM refresh, row activation,
precharge and physical DRAM timing are not implemented.
--------------------------------------------------------------------------------
*/

//======================================================
// DRAM ARRAY
// Single bank: 8192 words x 32 bits
//======================================================

module dram_array (
    input wire clk,
    input wire en,
    input wire we,

    input wire [12:0] addr,
    input wire [31:0] wdata,
    input wire [3:0] wstrb,

    output reg [31:0] rdata
);

    reg [31:0] mem [0:8191];
    integer i;

    always @(posedge clk) begin
        if (en) begin
            if (we) begin
                for (i = 0; i < 4; i = i + 1) begin
                    if (wstrb[i])
                        mem[addr][i*8 +: 8]
                            <= wdata[i*8 +: 8];
                end
            end else begin
                rdata <= mem[addr];
            end
        end
    end

endmodule


module dram_controller (
    input wire ACLK,
    input wire ARESETN,

    // AXI Write Address Channel
    input wire [31:0] AWADDR,
    input wire AWVALID,
    output wire AWREADY,

    // AXI Write Data Channel
    input wire [31:0] WDATA,
    input wire [3:0] WSTRB,
    input wire WVALID,
    output wire WREADY,

    // AXI Write Response Channel
    output reg [1:0] BRESP,
    output reg BVALID,
    input wire BREADY,

    // AXI Read Address Channel
    input wire [31:0] ARADDR,
    input wire ARVALID,
    output wire ARREADY,

    // AXI Read Data Channel
    output reg [31:0] RDATA,
    output reg [1:0] RRESP,
    output reg RVALID,
    input wire RREADY
);

    localparam IDLE       = 3'd0;
    localparam WRITE_MEM  = 3'd1;
    localparam WRITE_RESP = 3'd2;
    localparam READ_MEM   = 3'd3;
    localparam READ_CAP   = 3'd4;
    localparam READ_RESP  = 3'd5;

    reg [2:0] state;

    reg aw_pending, w_pending;
    reg [31:0] aw_addr;
    reg [12:0] mem_addr;
    reg [31:0] mem_wdata;
    reg [3:0] mem_wstrb;

    wire mem_en, mem_we;
    wire [31:0] mem_rdata;

    // Accept write address and data independently.
    assign AWREADY = ARESETN && (state == IDLE) && !aw_pending;
    assign WREADY  = ARESETN && (state == IDLE) && !w_pending;
    assign ARREADY = ARESETN && (state == IDLE) &&
                     !aw_pending && !w_pending && !AWVALID && !WVALID;

    // Memory access takes place on the clock edge in these states.
    assign mem_en = ARESETN && ((state == WRITE_MEM) || (state == READ_MEM));
    assign mem_we = (state == WRITE_MEM);

    dram_array u_array (
        .clk(ACLK),
        .en(mem_en),
        .we(mem_we),
        .addr(mem_addr),
        .wdata(mem_wdata),
        .wstrb(mem_wstrb),
        .rdata(mem_rdata)
    );

    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN) begin
            state     <= IDLE;
            aw_pending <= 0;
            w_pending  <= 0;
            aw_addr   <= 0;
            BVALID    <= 0;
            BRESP     <= 0;
            RDATA     <= 0;
            RRESP     <= 0;
            RVALID    <= 0;
            mem_addr  <= 0;
            mem_wdata <= 0;
            mem_wstrb <= 0;
        end else begin
            case (state)
                IDLE: begin
                    if (AWVALID && AWREADY) begin
                        aw_addr <= AWADDR;
                        aw_pending <= 1;
                    end
                    if (WVALID && WREADY) begin
                        mem_wdata <= WDATA;
                        mem_wstrb <= WSTRB;
                        w_pending <= 1;
                    end

                    if (aw_pending && w_pending) begin
                        aw_pending <= 0;
                        w_pending <= 0;
                        // Only aligned addresses within 32 KB are supported.
                        if (aw_addr[31:15] != 0 || aw_addr[1:0] != 0) begin
                            BRESP <= 2'b10;
                            BVALID <= 1;
                            state <= WRITE_RESP;
                        end else begin
                            mem_addr <= aw_addr[14:2];
                            state <= WRITE_MEM;
                        end
                    end else if (ARVALID && ARREADY) begin
                        if (ARADDR[31:15] != 0 || ARADDR[1:0] != 0) begin
                            RDATA <= 0;
                            RRESP <= 2'b10;
                            RVALID <= 1;
                            state <= READ_RESP;
                        end else begin
                            mem_addr <= ARADDR[14:2];
                            state <= READ_MEM;
                        end
                    end
                end

                WRITE_MEM: begin
                    BRESP <= 2'b00;
                    BVALID <= 1;
                    state <= WRITE_RESP;
                end

                WRITE_RESP: begin
                    if (BVALID && BREADY) begin
                        BVALID <= 0;
                        state <= IDLE;
                    end
                end

                READ_MEM: begin
                    state <= READ_CAP;
                end

                READ_CAP: begin
                    RDATA <= mem_rdata;
                    RRESP <= 2'b00;
                    RVALID <= 1;
                    state <= READ_RESP;
                end

                READ_RESP: begin
                    if (RVALID && RREADY) begin
                        RVALID <= 0;
                        state <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
