module tb_ahb_alu_slave;

    reg hclk, hresetn, hsel, hwrite, hready;
    reg [31:0] haddr, hwdata;
    reg [1:0] htrans;
    reg [2:0] hsize;

    wire [31:0] hrdata;
    wire hreadyout, hresp;

    ahb_alu_slave dut (
        .hclk(hclk),
        .hresetn(hresetn),
        .hsel(hsel),
        .haddr(haddr),
        .htrans(htrans),
        .hwrite(hwrite),
        .hsize(hsize),
        .hready(hready),
        .hwdata(hwdata),
        .hrdata(hrdata),
        .hreadyout(hreadyout),
        .hresp(hresp)
    );

    always #5 hclk = ~hclk;

    task ahb_write;
        input [31:0] addr;
        input [31:0] data;
        begin
            @(negedge hclk);
            hsel = 1;
            htrans = 2'b10;
            hwrite = 1;
            haddr = addr;   
        
            @(negedge hclk);
            hsel = 0;
            htrans = 2'b00;
            hwdata = data;

            @(negedge hclk);
        end
    endtask

    task ahb_read;
        input [31:0] addr;
        begin
            @(negedge hclk);
            hsel = 1;
            htrans = 2'b10;
            hwrite = 0;
            haddr = addr;

            @(negedge hclk);
            hsel = 0;
            htrans = 2'b00;

            #1;
            $display("Address = %h, Read data = %h",
                     addr, hrdata);

            @(negedge hclk);
        end
    endtask

    initial begin
        hclk = 0;
        hresetn = 0;
        hsel = 0;
        hwrite = 0;
        hready = 1;
        haddr = 0;
        hwdata = 0;
        htrans = 0;
        hsize = 3'b010;

        #20;
        hresetn = 1;

        ahb_write(32'h00, 5);  // Operand A
        ahb_write(32'h04, 3);  // Operand B
        ahb_write(32'h08, 0);  // Operation select

        ahb_read(32'h00);
        ahb_read(32'h04);
        ahb_read(32'h0C);      // ALU result

        #20;
        $finish;
    end

endmodule