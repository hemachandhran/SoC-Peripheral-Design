/*
--------------------------------------------------------------------------------
Exercise 8: AXI4-Lite Based 32-Bit ALU Peripheral

Description:
Design an AXI4-Lite slave interface for a 32-bit ALU. The master can
write two operands and select an ALU operation through memory-mapped
registers. The ALU result can be read through the AXI interface.

Features:
- AXI4-Lite slave interface
- Two 32-bit input operands
- Supports ADD, SUB, AND and OR operations
- Independent address and data channels
- Handshake-based data transfer
- Memory-mapped register interface
- Read and write response handling
- Synthesizable RTL design

Register Map:
REG1 (0x00) -> First operand (A)
REG2 (0x04) -> Second operand (B)
REG3 (0x08) -> ALU operation selection
REG4 (0x0C) -> ALU result (read-only)

--------------------------------------------------------------------------------
*/

`timescale 1ns/1ps

module alu_core (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [1:0]  op,
    output reg  [31:0] result
);

    always @(*) begin
        case (op)
            2'b00: result = a + b;
            2'b01: result = a - b;
            2'b10: result = a & b;
            2'b11: result = a | b;
            default: result = 32'b0;
        endcase
    end

endmodule


module axi_alu_top (
    input  wire        aclk,
    input  wire        aresetn,

    // Write Address Channel
    input  wire [31:0] awaddr,
    input  wire        awvalid,
    output wire        awready,

    // Write Data Channel
    input  wire [31:0] wdata,
    input  wire        wvalid,
    output wire        wready,

    // Write Response Channel
    output reg  [1:0]  bresp,
    output reg         bvalid,
    input  wire        bready,

    // Read Address Channel
    input  wire [31:0] araddr,
    input  wire        arvalid,
    output wire        arready,

    // Read Data Channel
    output reg  [31:0] rdata,
    output reg  [1:0]  rresp,
    output reg         rvalid,
    input  wire        rready
);

    reg [31:0] reg_a, reg_b;
    reg [1:0] reg_op;

    wire [31:0] alu_result;

    reg [31:0] saved_awaddr, saved_wdata;
    reg aw_pending, w_pending;

    assign awready = !aw_pending && !bvalid;
    assign wready  = !w_pending  && !bvalid;
    assign arready = !rvalid;

    // ALU Instance
    alu_core u_alu (
        .a      (reg_a),
        .b      (reg_b),
        .op     (reg_op),
        .result (alu_result)
    );

    // Write Logic
    always @(posedge aclk or negedge aresetn) begin

        if (!aresetn) begin
            reg_a        <= 32'b0;
            reg_b        <= 32'b0;
            reg_op       <= 2'b0;
            saved_awaddr <= 32'b0;
            saved_wdata  <= 32'b0;
            aw_pending   <= 1'b0;
            w_pending    <= 1'b0;
            bvalid       <= 1'b0;
            bresp        <= 2'b00;
        end

        else begin

            if (awvalid && awready) begin
                saved_awaddr <= awaddr;
                aw_pending   <= 1'b1;
            end

            if (wvalid && wready) begin
                saved_wdata <= wdata;
                w_pending   <= 1'b1;
            end

            if (aw_pending && w_pending && !bvalid) begin

                case (saved_awaddr[3:0])

                    4'h0: reg_a  <= saved_wdata;
                    4'h4: reg_b  <= saved_wdata;
                    4'h8: reg_op <= saved_wdata[1:0];
                    default: ;

                endcase

                aw_pending <= 1'b0;
                w_pending  <= 1'b0;
                bvalid     <= 1'b1;

                bresp <= (saved_awaddr[3:0] == 4'h0 ||
                          saved_awaddr[3:0] == 4'h4 ||
                          saved_awaddr[3:0] == 4'h8)
                         ? 2'b00 : 2'b10;
            end

            if (bvalid && bready)
                bvalid <= 1'b0;

        end
    end


    // Read Logic
    always @(posedge aclk or negedge aresetn) begin

        if (!aresetn) begin
            rdata  <= 32'b0;
            rresp  <= 2'b00;
            rvalid <= 1'b0;
        end

        else begin

            if (arvalid && arready) begin

                case (araddr[3:0])

                    4'h0: rdata <= reg_a;
                    4'h4: rdata <= reg_b;
                    4'h8: rdata <= {30'b0, reg_op};
                    4'hC: rdata <= alu_result;

                    default: rdata <= 32'hDEAD_BEEF;

                endcase

                rresp <= (araddr[3:0] == 4'h0 ||
                          araddr[3:0] == 4'h4 ||
                          araddr[3:0] == 4'h8 ||
                          araddr[3:0] == 4'hC)
                         ? 2'b00 : 2'b10;

                rvalid <= 1'b1;

            end

            else if (rvalid && rready) begin
                rvalid <= 1'b0;
            end

        end
    end

endmodule