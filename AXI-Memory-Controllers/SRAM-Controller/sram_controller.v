/*
--------------------------------------------------------------------------------
Exercise 10: AXI4-Lite Based SRAM Controller

Description:
Design an AXI4-Lite-style controller to interface with a 32 KB SRAM.
The controller handles read and write transactions from an AXI master
and manages data transfer between the AXI interface and SRAM.

Features:
- 32 KB SRAM (8192 words x 32 bits)
- Independent write address and data channels
- Byte-enabled writes using WSTRB
- Synchronous SRAM read and write operations
- FSM-based memory controller
- Read and write response handling
- One outstanding transaction at a time

Memory Interface:
- 13-bit word address
- 32-bit data width
- 4-bit write strobe

--------------------------------------------------------------------------------
*/


//======================================================
//            SRAM MEMORY ARRAY
//======================================================

module sram_memory_array (
    input              clk,
    input              mem_en,
    input              mem_we,
    input      [12:0]  mem_addr,
    input      [31:0]  mem_wdata,
    input      [3:0]   mem_wstrb,
    output reg [31:0]  mem_rdata
);

    reg [31:0] mem [0:8191];
    integer i;

    initial begin
        mem_rdata = 32'b0;

        for (i = 0; i < 8192; i = i + 1)
            mem[i] = 32'b0;
    end

    always @(posedge clk) begin
        if (mem_en) begin
            if (mem_we) begin
                if (mem_wstrb[0])
                    mem[mem_addr][7:0] <= mem_wdata[7:0];

                if (mem_wstrb[1])
                    mem[mem_addr][15:8] <= mem_wdata[15:8];

                if (mem_wstrb[2])
                    mem[mem_addr][23:16] <= mem_wdata[23:16];

                if (mem_wstrb[3])
                    mem[mem_addr][31:24] <= mem_wdata[31:24];
            end
            else begin
                mem_rdata <= mem[mem_addr];
            end
        end
    end

endmodule


//======================================================
//        AXI4-LITE-STYLE SRAM CONTROLLER
//======================================================

module sram_controller (
    input             ACLK,
    input             ARESETn,

    // Write address channel
    input      [31:0] S_AXI_AWADDR,
    input             S_AXI_AWVALID,
    output            S_AXI_AWREADY,

    // Write data channel
    input      [31:0] S_AXI_WDATA,
    input      [3:0]  S_AXI_WSTRB,
    input             S_AXI_WVALID,
    output            S_AXI_WREADY,

    // Write response channel
    output            S_AXI_BVALID,
    input             S_AXI_BREADY,
    output     [1:0]  S_AXI_BRESP,

    // Read address channel
    input      [31:0] S_AXI_ARADDR,
    input             S_AXI_ARVALID,
    output            S_AXI_ARREADY,

    // Read data channel
    output reg [31:0] S_AXI_RDATA,
    output            S_AXI_RVALID,
    input             S_AXI_RREADY,
    output     [1:0]  S_AXI_RRESP,

    // SRAM interface
    output            mem_en,
    output            mem_we,
    output     [12:0] mem_addr,
    output     [31:0] mem_wdata,
    output     [3:0]  mem_wstrb,
    input      [31:0] mem_rdata
);

    // FSM states
    localparam IDLE       = 3'd0;
    localparam WRITE_MEM  = 3'd1;
    localparam WRITE_RESP = 3'd2;
    localparam READ_MEM   = 3'd3;
    localparam READ_CAP   = 3'd4;
    localparam READ_RESP  = 3'd5;

    reg [2:0] state;

    // Write channel buffers
    reg aw_pending;
    reg w_pending;

    reg [31:0] awaddr_reg;
    reg [31:0] wdata_reg;
    reg [3:0]  wstrb_reg;
    reg [31:0] araddr_reg;

    // Convert byte address to word address
    wire [12:0] word_addr;
    assign word_addr = araddr_reg[14:2];

    // READY signals
    assign S_AXI_AWREADY =
        ARESETn && (state == IDLE) && !aw_pending;

    assign S_AXI_WREADY =
        ARESETn && (state == IDLE) && !w_pending;

    assign S_AXI_ARREADY =
        ARESETn && (state == IDLE) &&
        !aw_pending && !w_pending &&
        !S_AXI_AWVALID && !S_AXI_WVALID;

    // Response signals
    assign S_AXI_BVALID = (state == WRITE_RESP);
    assign S_AXI_RVALID = (state == READ_RESP);

    assign S_AXI_BRESP = 2'b00;
    assign S_AXI_RRESP = 2'b00;

    // SRAM control signals
    assign mem_en =
        (state == WRITE_MEM) || (state == READ_MEM);

    assign mem_we = (state == WRITE_MEM);

    assign mem_addr =
        (state == WRITE_MEM) ? awaddr_reg[14:2] :
        (state == READ_MEM)  ? word_addr :
                               13'b0;

    assign mem_wdata = wdata_reg;
    assign mem_wstrb = wstrb_reg;


    //==================================================
    // CONTROLLER FSM
    //==================================================

    always @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            state       <= IDLE;
            aw_pending  <= 1'b0;
            w_pending   <= 1'b0;

            awaddr_reg  <= 32'b0;
            wdata_reg   <= 32'b0;
            wstrb_reg   <= 4'b0;
            araddr_reg  <= 32'b0;
            S_AXI_RDATA <= 32'b0;
        end
        else begin
            case (state)

                IDLE: begin
                    // Capture write address
                    if (S_AXI_AWVALID && S_AXI_AWREADY) begin
                        awaddr_reg <= S_AXI_AWADDR;
                        aw_pending <= 1'b1;
                    end

                    // Capture write data
                    if (S_AXI_WVALID && S_AXI_WREADY) begin
                        wdata_reg <= S_AXI_WDATA;
                        wstrb_reg <= S_AXI_WSTRB;
                        w_pending <= 1'b1;
                    end

                    // Start write when both channels are received
                    if ((aw_pending ||
                         (S_AXI_AWVALID && S_AXI_AWREADY)) &&
                        (w_pending ||
                         (S_AXI_WVALID && S_AXI_WREADY))) begin
                        state <= WRITE_MEM;
                    end
                    else if (S_AXI_ARVALID && S_AXI_ARREADY) begin
                        araddr_reg <= S_AXI_ARADDR;
                        state <= READ_MEM;
                    end
                end

                WRITE_MEM: begin
                    aw_pending <= 1'b0;
                    w_pending  <= 1'b0;
                    state <= WRITE_RESP;
                end

                WRITE_RESP: begin
                    if (S_AXI_BREADY)
                        state <= IDLE;
                end

                READ_MEM: begin
                    state <= READ_CAP;
                end

                READ_CAP: begin
                    S_AXI_RDATA <= mem_rdata;
                    state <= READ_RESP;
                end

                READ_RESP: begin
                    if (S_AXI_RREADY)
                        state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule