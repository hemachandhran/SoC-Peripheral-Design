module reg_rd_wr_tb;

reg         clk;
reg         rst;
reg         sel;
reg         wren;
reg  [19:0] addr;
reg  [31:0] wr_data;
wire [31:0] rd_data;

reg_rd_wr dut (
    .clk(clk),
    .rst(rst),
    .sel(sel),
    .wren(wren),
    .addr(addr),
    .wr_data(wr_data),
    .rd_data(rd_data)
);

// Clock Generation
always #5 clk = ~clk;

initial begin

    clk = 0;
    rst = 1;
    sel = 0;
    wren = 0;
    addr = 0;
    wr_data = 0;

    @(posedge clk);

    #5 rst = 0;
    sel = 1;
    wren = 1;

    // Cycle 1 : Write REG1
    #10;
    addr = 20'd0;
    wr_data = 32'hAAAA1111;

    // Cycle 2 : Write REG2
    #10;
    addr = 20'd4;
    wr_data = 32'hBBBB2222;

    // Cycle 3 : Write REG3
    #10;
    addr = 20'd8;
    wr_data = 32'hCCCC3333;

    // Cycle 4 : Write REG4
    #10;
    addr = 20'd12;
    wr_data = 32'hDDDD4444;

    // Cycle 5 : Read REG1
    #10;
    wren = 0;
    addr = 20'd0;

    // Cycle 6 : Read REG2
    #10;
    addr = 20'd4;

    // Cycle 7 : Read REG3
    #10;
    addr = 20'd8;

    // Cycle 8 : Read REG4
    #10;
    addr = 20'd12;

    #10;
    $finish;

end

endmodule