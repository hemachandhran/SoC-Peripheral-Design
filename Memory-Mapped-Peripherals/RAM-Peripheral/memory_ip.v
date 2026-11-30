/*
--------------------------------------------------------------------------------
Exercise 5: Memory-Mapped RAM Peripheral

Description:
Design a memory-mapped RAM IP core that allows data to be written into
and read from memory using a register-based interface.

Features:
- 256 memory locations (32-bit each)
- Synchronous read and write operations
- Memory access controlled through registers
- Register-based memory-mapped interface
- Synthesizable RTL design

Register Map:
REG1 (0x00) -> Memory select
REG2 (0x04) -> Read/Write control
REG3 (0x08) -> Memory address
REG4 (0x0C) -> Data to be written
REG5 (0x10) -> Memory read output

Output:
REG5 -> 32-bit data read from RAM

--------------------------------------------------------------------------------
*/
module memory1(
    input         clk,
    input         rst,
    input         sel,
    input         wen,
    input  [7:0] addr,
    input  [31:0] wr_data,
    output reg [31:0] rd_data
);

    reg [31:0] mem [0:(1<<8)-1];
    integer i;

    // Write Logic

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            for (i = 0; i < 256; i = i + 1)
                mem[i] <= 32'b0;
        end

        else if (wen && sel) begin

                mem[addr]<= wr_data;
        end
    end

    // Read Logic
 
    always @(posedge clk) begin

        if (rst) begin
            rd_data <= 32'b0;
        end

        else if (sel && !wen) begin

            rd_data<=mem[addr];

        end

    end

endmodule

module memory_ip(clk,rst,sel,wen,addr,wr_data,rd_data);

    input         clk;
    input         rst;
    input         sel;
    input         wen;
    input  [19:0] addr;
    input  [31:0] wr_data;
    output reg [31:0] rd_data;

    localparam ADDR1 = 20'd0;
    localparam ADDR2 = 20'd4;
    localparam ADDR3 = 20'd8;
    localparam ADDR4 = 20'd12;
    localparam ADDR5 = 20'd16;

    reg  [31:0] reg1, reg2, reg3, reg4, reg5;
    wire [31:0] mem_rd_data;  


    // Write Logic

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            reg1 <= 0;
            reg2 <= 0;
            reg3 <= 0;
            reg4 <= 0;
            reg5 <= 0;
        end

        else if (wen && sel) begin
            case (addr)

                ADDR1: reg1 <= wr_data;
                ADDR2: reg2 <= wr_data;
                ADDR3: reg3 <= wr_data;
                ADDR4: reg4 <= wr_data;
                ADDR5: reg5 <= wr_data;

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
                ADDR3: rd_data <= reg3;
                ADDR4: rd_data <= reg4;
                ADDR5: rd_data <= mem_rd_data;

                default: rd_data <= 32'b0;

            endcase
        end

    end

memory1 inst1(.clk(clk),.rst(rst),.sel(reg1[0]),.wen(reg2[0]),.addr(reg3[7:0]),.wr_data(reg4),.rd_data(mem_rd_data));

endmodule