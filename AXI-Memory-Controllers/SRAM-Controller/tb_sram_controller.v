module sram_controller_tb;

    reg ACLK, ARESETn;

    reg [31:0] S_AXI_AWADDR, S_AXI_WDATA;
    reg [3:0]  S_AXI_WSTRB;
    reg S_AXI_AWVALID, S_AXI_WVALID, S_AXI_BREADY;

    reg [31:0] S_AXI_ARADDR;
    reg S_AXI_ARVALID, S_AXI_RREADY;

    wire S_AXI_AWREADY, S_AXI_WREADY;
    wire S_AXI_BVALID;
    wire [1:0] S_AXI_BRESP;

    wire S_AXI_ARREADY;
    wire [31:0] S_AXI_RDATA;
    wire S_AXI_RVALID;
    wire [1:0] S_AXI_RRESP;

    wire mem_en, mem_we;
    wire [12:0] mem_addr;
    wire [31:0] mem_wdata, mem_rdata;
    wire [3:0] mem_wstrb;


    // SRAM Controller
    sram_controller dut (
        .ACLK(ACLK),
        .ARESETn(ARESETn),

        .S_AXI_AWADDR(S_AXI_AWADDR),
        .S_AXI_AWVALID(S_AXI_AWVALID),
        .S_AXI_AWREADY(S_AXI_AWREADY),

        .S_AXI_WDATA(S_AXI_WDATA),
        .S_AXI_WSTRB(S_AXI_WSTRB),
        .S_AXI_WVALID(S_AXI_WVALID),
        .S_AXI_WREADY(S_AXI_WREADY),

        .S_AXI_BVALID(S_AXI_BVALID),
        .S_AXI_BREADY(S_AXI_BREADY),
        .S_AXI_BRESP(S_AXI_BRESP),

        .S_AXI_ARADDR(S_AXI_ARADDR),
        .S_AXI_ARVALID(S_AXI_ARVALID),
        .S_AXI_ARREADY(S_AXI_ARREADY),

        .S_AXI_RDATA(S_AXI_RDATA),
        .S_AXI_RVALID(S_AXI_RVALID),
        .S_AXI_RREADY(S_AXI_RREADY),
        .S_AXI_RRESP(S_AXI_RRESP),

        .mem_en(mem_en),
        .mem_we(mem_we),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mem_rdata)
    );


    // SRAM Memory Array
    sram_memory_array mem_inst (
        .clk(ACLK),
        .mem_en(mem_en),
        .mem_we(mem_we),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_rdata(mem_rdata)
    );


    always #5 ACLK = ~ACLK;


    // AXI WRITE TASK
    task axi_write;
        input [31:0] addr;
        input [31:0] data;
        input [3:0] strb;
        begin
            @(negedge ACLK);
            S_AXI_AWADDR = addr;
            S_AXI_AWVALID = 1;
            S_AXI_WDATA = data;
            S_AXI_WSTRB = strb;
            S_AXI_WVALID = 1;

            // Wait for address and data acceptance
            wait (S_AXI_AWREADY && S_AXI_WREADY);
            @(posedge ACLK);

            @(negedge ACLK);
            S_AXI_AWVALID = 0;
            S_AXI_WVALID = 0;

            // Wait for write response
            wait (S_AXI_BVALID);

            #1;
            $display("Write Address = %h, Data = %h, WSTRB = %b",
                     addr, data, strb);

            // Accept write response
            @(negedge ACLK);
            S_AXI_BREADY = 1;

            @(negedge ACLK);
            S_AXI_BREADY = 0;
        end
    endtask


    // AXI READ TASK
    task axi_read;
        input [31:0] addr;
        begin
            @(negedge ACLK);
            S_AXI_ARADDR = addr;
            S_AXI_ARVALID = 1;

            // Wait for read address acceptance
            wait (S_AXI_ARREADY);
            @(posedge ACLK);

            @(negedge ACLK);
            S_AXI_ARVALID = 0;

            // Wait for read response
            wait (S_AXI_RVALID);

            #1;
            $display("Read Address = %h, Read Data = %h",
                     addr, S_AXI_RDATA);

            // Accept read response
            @(negedge ACLK);
            S_AXI_RREADY = 1;

            @(negedge ACLK);
            S_AXI_RREADY = 0;
        end
    endtask


    initial begin
        ACLK = 0;
        ARESETn = 0;

        S_AXI_AWADDR = 0;
        S_AXI_WDATA = 0;
        S_AXI_WSTRB = 0;
        S_AXI_AWVALID = 0;
        S_AXI_WVALID = 0;
        S_AXI_BREADY = 0;

        S_AXI_ARADDR = 0;
        S_AXI_ARVALID = 0;
        S_AXI_RREADY = 0;

        // Reset
        #20;
        ARESETn = 1;

        // Write data to SRAM
        axi_write(32'h00, 32'h12345678, 4'b1111);
        axi_write(32'h04, 32'hDEADBEEF, 4'b1111);

        // Read stored data
        axi_read(32'h00);
        axi_read(32'h04);

        // Partial byte write
        axi_write(32'h00, 32'hAABBCCDD, 4'b0011);

        // Read updated data
        axi_read(32'h00);

        #20;
        $finish;
    end

endmodule