module adder_ip_tb;

reg clk,rst,sel,wen;
reg [19:0] addr;
reg [31:0] wr_data;
wire [31:0] rd_data;

adder_ip dut(clk,rst,sel,wen,addr,wr_data,rd_data);

initial begin 
    clk=0;
    rst=1;
    sel=0;
    wen=0;
end

always #5 clk=~clk;

initial begin 

    #5;
    rst=0;
    sel=1;

    //write reg1
    wen=1;
    #10;
    addr=20'd0;
    wr_data=32'h00000001;

    //write reg2
    #10;
    addr=20'd4;
    wr_data=32'h000000ff;

    //read reg3
    
    #10;
    wen=0;
    addr=20'd8;
    
    //write reg1
    #10;
    wen=1;
    addr=20'd0;
    wr_data=32'h00000001;

    //write reg2
    #10;
    addr=20'd4;
    wr_data=32'h00000010;

    //read reg3
    
    #10;
    wen=0;
    addr=20'd8;
    

    #20 $finish;

end

endmodule