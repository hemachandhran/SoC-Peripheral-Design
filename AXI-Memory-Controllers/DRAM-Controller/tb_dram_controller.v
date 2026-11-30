module dram_controller_tb;

    reg ACLK, ARESETN;

    reg [31:0] AWADDR, WDATA;
    reg [3:0] WSTRB;
    reg AWVALID, WVALID, BREADY;

    reg [31:0] ARADDR;
    reg ARVALID, RREADY;

    wire AWREADY, WREADY;
    wire BVALID;
    wire [1:0] BRESP;

    wire ARREADY;
    wire [31:0] RDATA;
    wire RVALID;
    wire [1:0] RRESP;


    // DRAM Controller
    dram_controller dut (
        .ACLK(ACLK),
        .ARESETN(ARESETN),

        .AWADDR(AWADDR),
        .AWVALID(AWVALID),
        .AWREADY(AWREADY),

        .WDATA(WDATA),
        .WSTRB(WSTRB),
        .WVALID(WVALID),
        .WREADY(WREADY),

        .BVALID(BVALID),
        .BREADY(BREADY),
        .BRESP(BRESP),

        .ARADDR(ARADDR),
        .ARVALID(ARVALID),
        .ARREADY(ARREADY),

        .RDATA(RDATA),
        .RVALID(RVALID),
        .RREADY(RREADY),
        .RRESP(RRESP)
    );


    always #5 ACLK = ~ACLK;


    // AXI WRITE TASK
    task axi_write;
        input [31:0] addr;
        input [31:0] data;
        input [3:0] strb;
        begin
            @(negedge ACLK);
            AWADDR = addr;
            AWVALID = 1;
            WDATA = data;
            WSTRB = strb;
            WVALID = 1;

            // Wait for address and data acceptance
            wait (AWREADY && WREADY);
            @(posedge ACLK);

            @(negedge ACLK);
            AWVALID = 0;
            WVALID = 0;

            // Wait for write response
            wait (BVALID);

            #1;
            $display("Write Address = %h, Data = %h, WSTRB = %b",
                     addr, data, strb);

            // Accept write response
            @(negedge ACLK);
            BREADY = 1;

            @(negedge ACLK);
            BREADY = 0;
        end
    endtask


    // AXI READ TASK
    task axi_read;
        input [31:0] addr;
        begin
            @(negedge ACLK);
            ARADDR = addr;
            ARVALID = 1;

            // Wait for read address acceptance
            wait (ARREADY);
            @(posedge ACLK);

            @(negedge ACLK);
            ARVALID = 0;

            // Wait for read response
            wait (RVALID);

            #1;
            $display("Read Address = %h, Read Data = %h",
                     addr, RDATA);

            // Accept read response
            @(negedge ACLK);
            RREADY = 1;

            @(negedge ACLK);
            RREADY = 0;
        end
    endtask


    initial begin
        #2000;
        $display("Simulation timeout");
        $finish;
    end


    initial begin
        $dumpfile("dram_controller.vcd");
        $dumpvars(0, dram_controller_tb);

        ACLK = 0;
        ARESETN = 0;

        AWADDR = 0;
        WDATA = 0;
        WSTRB = 0;
        AWVALID = 0;
        WVALID = 0;
        BREADY = 0;

        ARADDR = 0;
        ARVALID = 0;
        RREADY = 0;

        // Reset
        #20;
        ARESETN = 1;

        // Write data to DRAM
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