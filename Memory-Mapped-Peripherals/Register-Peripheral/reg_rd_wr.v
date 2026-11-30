/*
--------------------------------------------------------------------------------
Exercise 1: Memory-Mapped Register Read/Write Peripheral

Description:
Design a simple memory-mapped SoC peripheral containing four 32-bit registers.
The peripheral supports synchronous write and synchronous read operations
through a simple register interface.

Features:
- Four 32-bit registers (reg1 - reg4)
- Memory-mapped addressing
- Synchronous write operation
- Synchronous read operation
- Active-high reset
- Register selection using address decoding

Address Map:
Address 0   -> reg1
Address 4   -> reg2
Address 8   -> reg3
Address 12  -> reg4

--------------------------------------------------------------------------------
*/

module reg_rd_wr (
    input         clk,
    input         rst,
    input         sel,
    input         wren,
    input  [19:0] addr,
    input  [31:0] wr_data,
    output reg [31:0] rd_data
);

    localparam ADDR1 = 20'd0;
    localparam ADDR2 = 20'd4;
    localparam ADDR3 = 20'd8;
    localparam ADDR4 = 20'd12;

    reg [31:0] reg1, reg2, reg3, reg4;

    // Write Logic

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            reg1 <= 32'b0;
            reg2 <= 32'b0;
            reg3 <= 32'b0;
            reg4 <= 32'b0;
        end

        else if (wren && sel) begin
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

        else if (sel && !wren) begin

            case (addr)

                ADDR1: rd_data <= reg1;
                ADDR2: rd_data <= reg2;
                ADDR3: rd_data <= reg3;
                ADDR4: rd_data <= reg4;

                default: rd_data <= 32'b0;

            endcase

        end

        else begin
            rd_data <= 32'b0;
        end

    end

endmodule