/*
--------------------------------------------------------------------------------
Exercise 2: Memory-Mapped 8-Bit Adder Peripheral

Description:
Design a simple combinational 8-bit adder Intellectual Property (IP) core.
The module accepts two 8-bit input operands and produces a 9-bit output to
accommodate the carry generated during addition.

Features:
- Two 8-bit input operands
- One 9-bit output (including carry-out)
- Pure combinational logic
- Continuous assignment implementation
- Synthesizable RTL design

Operation:
sum = a + b

Inputs:
a   -> First 8-bit operand
b   -> Second 8-bit operand

Output:
sum -> 9-bit addition result (includes carry-out)

--------------------------------------------------------------------------------
*/

module adder (
    input  [7:0] a,
    input  [7:0] b,
    output [8:0] sum
);

    assign sum = a + b;

endmodule


module adder_ip(
    input         clk,
    input         rst,
    input         sel,
    input         wen,
    input  [19:0] addr,
    input  [31:0] wr_data,
    output reg [31:0] rd_data
);

    localparam ADDR1 = 20'd0;
    localparam ADDR2 = 20'd4;
    localparam ADDR3 = 20'd8;
    localparam ADDR4 = 20'd12;

    reg  [31:0] reg1, reg2, reg3, reg4;
    wire [8:0]  w_sum;


    // Write Logic

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            reg1 <= 0;
            reg2 <= 0;
            reg3 <= 0;
            reg4 <= 0;
        end

        else if (wen && sel) begin
            case (addr)

                ADDR1: reg1 <= wr_data;
                ADDR2: reg2 <= wr_data;
                ADDR3: reg3 <= wr_data;
                ADDR4: reg4 <= wr_data;

                default: ;

            endcase
        end
    end



    // Read Logic
 
    always @(posedge clk) begin

        if (rst) begin
            rd_data <= 32'b0;
        end

        else if (sel && !wen) begin

            case (addr)

                ADDR1: rd_data <= reg1;
                ADDR2: rd_data <= reg2;
                ADDR3: rd_data <= w_sum;
                ADDR4: rd_data <= reg4;

                default: rd_data <= 32'b0;

            endcase
        end

    end


    // 8-bit Adder IP
    
    adder inst1 (
        .a   (reg1[7:0]),
        .b   (reg2[7:0]),
        .sum (w_sum)
    );

endmodule