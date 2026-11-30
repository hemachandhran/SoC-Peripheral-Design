`timescale 1ns/1ps

module axi_alu_top_tb;

    reg aclk, aresetn;
    reg [31:0] awaddr, wdata, araddr;
    reg awvalid, wvalid, bready;
    reg arvalid, rready;

    wire awready, wready, arready;
    wire [1:0] bresp, rresp;
    wire bvalid, rvalid;
    wire [31:0] rdata;

    axi_alu_top dut (
        .aclk(aclk),
        .aresetn(aresetn),
        .awaddr(awaddr),
        .awvalid(awvalid),
        .awready(awready),
        .wdata(wdata),
        .wvalid(wvalid),
        .wready(wready),
        .bresp(bresp),
        .bvalid(bvalid),
        .bready(bready),
        .araddr(araddr),
        .arvalid(arvalid),
        .arready(arready),
        .rdata(rdata),
        .rresp(rresp),
        .rvalid(rvalid),
        .rready(rready)
    );

    always #5 aclk = ~aclk;


    // AXI WRITE TASK
    task axi_write;
        input [31:0] addr;
        input [31:0] data;
        begin
            // Send write address and data
            @(negedge aclk);
            awaddr = addr;
            awvalid = 1;
            wdata = data;
            wvalid = 1;

            // Wait for both handshakes
            @(posedge aclk);
            while (!(awready && wready))
                @(posedge aclk);

            @(negedge aclk);
            awvalid = 0;
            wvalid = 0;

            // Wait for write response
            wait (bvalid);

            #1;
            $display("Write Address = %h, Data = %h, BRESP = %b",
                     addr, data, bresp);

            // Accept write response
            @(negedge aclk);
            bready = 1;

            @(negedge aclk);
            bready = 0;
        end
    endtask


    // AXI READ TASK
    task axi_read;
        input [31:0] addr;
        begin
            // Send read address
            @(negedge aclk);
            araddr = addr;
            arvalid = 1;

            // Wait for read address handshake
            @(posedge aclk);
            while (!arready)
                @(posedge aclk);

            @(negedge aclk);
            arvalid = 0;

            // Wait for read response
            wait (rvalid);

            #1;
            $display("Read Address = %h, Data = %h, RRESP = %b",
                     addr, rdata, rresp);

            // Accept read response
            @(negedge aclk);
            rready = 1;

            @(negedge aclk);
            rready = 0;
        end
    endtask


    initial begin
        aclk = 0;
        aresetn = 0;

        awaddr = 0;
        wdata = 0;
        araddr = 0;

        awvalid = 0;
        wvalid = 0;
        bready = 0;

        arvalid = 0;
        rready = 0;

        // Reset
        #20;
        aresetn = 1;

        // Write operands
        axi_write(32'h00, 32'd10);
        axi_write(32'h04, 32'd5);

        // ADD
        axi_write(32'h08, 32'd0);
        axi_read(32'h0C);

        // SUB
        axi_write(32'h08, 32'd1);
        axi_read(32'h0C);

        // AND
        axi_write(32'h08, 32'd2);
        axi_read(32'h0C);

        // OR
        axi_write(32'h08, 32'd3);
        axi_read(32'h0C);

        // Read operands and operation
        axi_read(32'h00);
        axi_read(32'h04);
        axi_read(32'h08);

        // Invalid address test
        axi_write(32'h10, 32'd100);
        axi_read(32'h10);

        #20;
        $finish;
    end

endmodule