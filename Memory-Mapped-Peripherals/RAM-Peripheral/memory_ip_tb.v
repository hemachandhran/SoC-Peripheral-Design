module memory_ip_tb;

    reg         clk;
    reg         rst;
    reg         sel;
    reg         wen;
    reg  [19:0] addr;
    reg  [31:0] wr_data;
    wire [31:0] rd_data;

    reg [31:0] data;

    memory_ip dut (
        .clk(clk),
        .rst(rst),
        .sel(sel),
        .wen(wen),
        .addr(addr),
        .wr_data(wr_data),
        .rd_data(rd_data)
    );

    always #5 clk = ~clk;


    task write;
        input [19:0] a;
        input [31:0] d;
        begin
            @(negedge clk);
            sel     = 1'b1;
            wen     = 1'b1;
            addr    = a;
            wr_data = d;

            @(posedge clk);
            #1;

            sel = 1'b0;
            wen = 1'b0;
        end
    endtask


    task read;
        input [19:0] a;
        begin
            @(negedge clk);
            sel  = 1'b1;
            wen  = 1'b0;
            addr = a;

            // memory1 read
            @(posedge clk);

            // memory_ip receives mem_rd_data
            @(posedge clk);

            #1;
            data = rd_data;

            sel = 1'b0;
        end
    endtask


    initial begin

        clk     = 0;
        rst     = 1;
        sel     = 0;
        wen     = 0;
        addr    = 0;
        wr_data = 0;

        #10;
        rst = 0;

        // -------------------------
        // WRITE memory[10]
        // -------------------------

        write(20'd0,  32'd1);          // reg1 = 1
        write(20'd4,  32'd1);          // reg2 = 1
        write(20'd8,  32'd10);         // reg3 = 10
        write(20'd12, 32'hDEADBEEF);   // reg4 = DEADBEEF

        // Allow memory1 to perform write
        @(posedge clk);
        @(posedge clk);

        // -------------------------
        // READ memory[10]
        // -------------------------

        write(20'd4, 32'd0);            // reg2 = 0

        read(20'd16);                   // reg5

        $display("Read data = %h", data);

        if (data == 32'hDEADBEEF)
            $display("PASS");
        else
            $display("FAIL");

        #20;
        $finish;

    end

endmodule