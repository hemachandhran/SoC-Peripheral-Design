/*
--------------------------------------------------------------------------------
Exercise 4: Memory-Mapped ALU Peripheral

Description:
Design a simple memory-mapped ALU IP core that performs arithmetic and
logical operations on two 8-bit input operands. The operation is selected
using a 4-bit command register, and the result is available through an
output register.

Features:
- Two 8-bit input operands
- 4-bit operation selection
- Supports 16 arithmetic and logical operations
- Register-based read/write interface
- Synthesizable RTL design

Register Map:
REG1 (0x00) -> First operand (A)
REG2 (0x04) -> Second operand (B)
REG3 (0x08) -> Operation command
REG4 (0x0C) -> ALU output

Output:
REG4 -> ALU result (16-bit)

--------------------------------------------------------------------------------
*/

module alu(a,b,command,y);

input [7:0] a,b;
input [3:0] command;
output reg [15:0] y;

parameter ADD=4'b0000,INC=4'b0001,SUB=4'b0010,DEC=4'b0011,MUL=4'b0100,DIV=4'b0101,REM=4'b0110,SHL=4'b0111,SHR=4'b1000,
          AND=4'b1001,OR=4'b1010,INV=4'b1011,NAND=4'b1100,NOR=4'b1101,XOR=4'b1110,XNOR=4'b1111;

always @(*) begin

    case(command)

        ADD:y=a+b;
        INC:y=a+1;
        SUB:y=a-b;
        DEC:y=a-1;
        MUL:y=a*b;
        DIV:
            y = (b != 0) ? a/b : 16'hxxxx;

        REM:
            y = (b != 0) ? a%b : 16'hxxxx;
        SHL:y=a<<1;
        SHR:y=a>>1;
        AND:y=a&b;
        OR: y=a|b;
        INV:y=~a;
        NAND:y=~(a&b);
        NOR:y=~(a|b);
        XOR:y=a^b;
        XNOR:y=~(a^b);
        default: y=16'hxxxx;

    endcase

end

endmodule

module alu_ip(
    input         clk,
    input         rst,
    input         sel,
    input         wen,
    input  [19:0] addr,
    input  [31:0] wr_data,
    output reg [31:0] rd_data
);

    parameter ADDR1 = 20'd0;
    parameter ADDR2 = 20'd4;
    parameter ADDR3 = 20'd8;
    parameter ADDR4 = 20'd12;

    reg  [31:0] reg1, reg2, reg3, reg4;
    wire [15:0] out;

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
                ADDR3: rd_data <= reg3;
                ADDR4: rd_data <= out;

                default: rd_data <= 32'b0;

            endcase
        end

    end

    // 8-BIT ALU IP

    alu inst1(.a(reg1[7:0]),.b(reg2[7:0]),.command(reg3[3:0]),.y(out));

endmodule
