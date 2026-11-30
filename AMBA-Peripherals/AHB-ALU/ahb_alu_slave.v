/*
--------------------------------------------------------------------------------
Exercise 7: AHB-Based 4-Bit ALU Peripheral

Description:
Design an AHB slave interface for a 4-bit ALU. The master can write two
operands and select an ALU operation through memory-mapped registers.
The result can be read through the AHB interface.

Features:
- AHB-Lite slave interface
- Two 4-bit input operands
- Supports ADD, SUB, AND and OR operations
- Pipelined address and control signals
- Memory-mapped register interface
- Synthesizable RTL design

Register Map:
REG1 (0x00) -> First operand (A)
REG2 (0x04) -> Second operand (B)
REG3 (0x08) -> ALU operation selection
REG4 (0x0C) -> ALU result (read-only)

Output:
HRDATA    -> 32-bit read data
HREADYOUT -> Slave ready signal
HRESP     -> Transfer response

--------------------------------------------------------------------------------
*/

module alu_4(A,B,operation,result);

input [3:0] A;
input [3:0] B;
input [1:0] operation;
output reg [3:0] result;

always@(*)begin
    case(operation)
        2'b00:result=A+B;
        2'b01:result=A-B;
        2'b10:result=A&B;
        2'b11:result=A|B;
        default: result=2'b00;
    endcase
end

endmodule


module ahb_alu_slave (
    input hclk,
    input hresetn,
    input hsel,
    input [31:0] haddr,
    input [1:0] htrans,
    input hwrite,
    input [2:0] hsize,
    input hready,
    input [31:0] hwdata,

    output reg [31:0] hrdata,
    output wire hreadyout,
    output wire hresp
);

    reg [3:0] operand_A;
    reg [3:0] operand_B;
    reg [1:0] operation;

    wire [3:0] alu_result;

    reg [31:0] addr_reg;
    reg write_reg;
    reg transfer_reg;

    wire valid_address;

    assign valid_address = (addr_reg[7:0] <= 8'h0C);

    assign hreadyout = 1'b1;
    assign hresp = 1'b0;

    alu_4 alu (
        .A(operand_A),
        .B(operand_B),
        .operation(operation),
        .result(alu_result)
    );

    // Address and Control Pipelining

    always @(posedge hclk or negedge hresetn) begin
        if (!hresetn) begin
            addr_reg     <= 32'b0;
            write_reg    <= 1'b0;
            transfer_reg <= 1'b0;
        end
        else if (hready) begin
            transfer_reg <= hsel && htrans[1];
            write_reg    <= hwrite;
            addr_reg     <= haddr;
        end
    end

    // Write Logic

    always @(posedge hclk or negedge hresetn) begin
        if (!hresetn) begin
            operand_A <= 4'b0;
            operand_B <= 4'b0;
            operation <= 2'b0;
        end
        else if (hready && transfer_reg && write_reg && valid_address) begin
            case (addr_reg[3:2])
                2'b00: operand_A <= hwdata[3:0];
                2'b01: operand_B <= hwdata[3:0];
                2'b10: operation <= hwdata[1:0];
                default: ;
            endcase
        end
    end

    // Read Logic

    always @(*) begin
        hrdata = 32'b0;

        if (transfer_reg && !write_reg && valid_address) begin
            case (addr_reg[3:2])
                2'b00: hrdata = {28'b0, operand_A};
                2'b01: hrdata = {28'b0, operand_B};
                2'b10: hrdata = {30'b0, operation};
                2'b11: hrdata = {28'b0, alu_result};
                default: hrdata = 32'b0;
            endcase
        end
    end

endmodule