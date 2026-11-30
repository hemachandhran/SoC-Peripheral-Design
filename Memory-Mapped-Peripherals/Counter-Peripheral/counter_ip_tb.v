module counter_ip_tb;

reg clk, rst, sel, wen;
reg [19:0] addr;
reg [31:0] wr_data;
wire [31:0] rd_data;

counter_ip dut(clk, rst, sel, wen, addr, wr_data, rd_data);

initial begin
    clk = 0;
    rst = 1;
    sel = 0;
    wen = 0;
    addr = 0;
    wr_data = 0;
end

always #5 clk = ~clk;

initial begin

    // Reset
    #12;
    rst = 0;
    sel = 1;

    // Enable counter
    wen = 1;
    addr = 20'd0;
    wr_data = 32'h00000001;

    // Read counter output
    #50;
    wen = 0;
    addr = 20'd4;

    // Disable counter
    #20;
    wen = 1;
    addr = 20'd0;
    wr_data = 32'h00000000;

    // Read counter output
    #10;
    wen = 0;
    addr = 20'd4;

    // Enable counter again
    #20;
    wen = 1;
    addr = 20'd0;
    wr_data = 32'h00000001;

    // Read counter output
    #50;
    wen = 0;
    addr = 20'd4;

    #20 $finish;

end

endmodule