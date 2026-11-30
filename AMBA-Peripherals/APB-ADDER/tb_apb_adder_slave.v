module apb_adder_slave_tb;

    reg PCLK, PRESETn;
    reg [31:0] PADDR, PWDATA;
    reg PWRITE, PSEL, PENABLE;

    wire [31:0] PRDATA;
    wire PREADY, PSLVERR;

    apb_adder_slave dut (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PADDR(PADDR),
        .PWRITE(PWRITE),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .PSLVERR(PSLVERR)
    );

    always #5 PCLK = ~PCLK;


    // APB WRITE TASK
    task apb_write;
        input [31:0] addr;
        input [31:0] data;
        begin
            // Setup phase
            @(negedge PCLK);
            PSEL = 1;
            PENABLE = 0;
            PWRITE = 1;
            PADDR = addr;
            PWDATA = data;

            // Access phase
            @(negedge PCLK);
            PENABLE = 1;

            @(negedge PCLK);
            PSEL = 0;
            PENABLE = 0;
            PWRITE = 0;
        end
    endtask


    // APB READ TASK
    task apb_read;
        input [31:0] addr;
        begin
            // Setup phase
            @(negedge PCLK);
            PSEL = 1;
            PENABLE = 0;
            PWRITE = 0;
            PADDR = addr;

            // Access phase
            @(negedge PCLK);
            PENABLE = 1;

            @(posedge PCLK);
            #1;
            $display("Address = %h, Read data = %h, PSLVERR = %b",
                     addr, PRDATA, PSLVERR);

            @(negedge PCLK);
            PSEL = 0;
            PENABLE = 0;
        end
    endtask


    initial begin
        PCLK = 0;
        PRESETn = 0;
        PADDR = 0;
        PWDATA = 0;
        PWRITE = 0;
        PSEL = 0;
        PENABLE = 0;

        // Reset
        #20;
        PRESETn = 1;

        // Write operands
        apb_write(32'h00, 32'd5);
        apb_write(32'h04, 32'd3);

        // Read operands and result
        apb_read(32'h00);
        apb_read(32'h04);
        apb_read(32'h08);

        // Write to scratchpad
        apb_write(32'h0C, 32'hDEADBEEF);
        apb_read(32'h0C);

        // Attempt to write to read-only result register
        apb_write(32'h08, 32'd10);

        // Test invalid address
        apb_read(32'h10);

        #20;
        $finish;
    end

endmodule