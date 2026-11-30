/*
--------------------------------------------------------------------------------
Exercise 6: APB-Based 8-Bit Adder Peripheral

Description:
Design an APB slave interface for an 8-bit adder IP. The master can write
two operands through APB registers and read the addition result from the
result register.

Features:
- APB slave interface
- Two 8-bit input operands
- 9-bit addition result
- Memory-mapped register interface
- Read-only result register
- APB error response for invalid writes and addresses
- Synthesizable RTL design

Register Map:
REG1 (0x00) -> First operand (A)
REG2 (0x04) -> Second operand (B)
REG3 (0x08) -> Adder result (read-only)
REG4 (0x0C) -> Scratchpad register

Output:
PRDATA -> 32-bit read data
PREADY -> Slave ready signal
PSLVERR -> Error response

--------------------------------------------------------------------------------
*/

module my_adder1(
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [8:0] sum
);

    assign sum = a + b;

endmodule


module apb_adder_slave(

    input  wire        PCLK,
    input  wire        PRESETn,

    input  wire [31:0] PADDR,
    input  wire        PWRITE,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire [31:0] PWDATA,

    output reg  [31:0] PRDATA,
    output wire        PREADY,
    output reg         PSLVERR
);

    reg [31:0] reg1;
    reg [31:0] reg2;
    reg [31:0] reg4;

    wire [8:0] w_sum;

    parameter ADDR_REG1 = 4'h0,
              ADDR_REG2 = 4'h4,
              ADDR_REG3 = 4'h8,
              ADDR_REG4 = 4'hC;

    assign PREADY = 1'b1;

    // Write Logic

    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin
            reg1    <= 32'h0;
            reg2    <= 32'h0;
            reg4    <= 32'h0;
            PSLVERR <= 1'b0;
        end

        else begin

            PSLVERR <= 1'b0;

            if (PSEL && PWRITE && PENABLE) begin

                case (PADDR[3:0])

                    ADDR_REG1: reg1 <= PWDATA;
                    ADDR_REG2: reg2 <= PWDATA;
                    ADDR_REG4: reg4 <= PWDATA;
                    ADDR_REG3: PSLVERR <= 1'b1;

                    default: PSLVERR <= 1'b1;

                endcase
            end
        end
    end


    // Read Logic

    always @(posedge PCLK or negedge PRESETn) begin

        if (!PRESETn) begin
            PRDATA <= 32'h0;
        end

        else begin

            if (PSEL && !PWRITE) begin

                case (PADDR[3:0])

                    ADDR_REG1: PRDATA <= reg1;
                    ADDR_REG2: PRDATA <= reg2;
                    ADDR_REG3: PRDATA <= {23'b0, w_sum};
                    ADDR_REG4: PRDATA <= reg4;

                    default: PRDATA <= 32'hDEADBEEF;

                endcase
            end

            else begin
                PRDATA <= 32'h0;
            end
        end
    end


    // Adder IP

    my_adder1 inst1 (
        .a(reg1[7:0]),
        .b(reg2[7:0]),
        .sum(w_sum)
    );

endmodule