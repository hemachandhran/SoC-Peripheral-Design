/* 
-------------------------------------------------------------------------------- 
Exercise 3: Memory-Mapped Counter Peripheral 
 
Description: 
Design a simple memory-mapped counter Intellectual Property (IP) core. 
The module uses a register-based read/write interface to control and monitor 
the counter value. The counter is enabled using a control register, and its 
current value can be read through an output register. 
 
Features: 
- Register 1 used for counter enable control 
- Register 2 used to read the counter output 
- Counter operation controlled by reg1[0] 
- Register-based read/write interface 
- Synthesizable RTL design 
 
Operation: 
When reg1[0] = 1, the counter is enabled and starts counting. 
When reg1[0] = 0, the counter is disabled. 
 
Output: 
reg2 -> Counter output value 

-------------------------------------------------------------------------------- 
*/

module counter (clk,rst,en,count_out);
    input clk,rst,en;
    output reg [3:0] count_out;

    always@(posedge clk)begin
        if(rst)
            count_out<=0;
        else if(count_out==4'd15 && en==1)
            count_out<=0;
        else if(en==1)
            count_out<=count_out+1'd1;
    end
    
endmodule


module counter_ip(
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
    wire [3:0] w_count_out;
    wire counter_en;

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
                ADDR2: rd_data <= w_count_out;
                ADDR3: rd_data <= reg3;
                ADDR4: rd_data <= reg4;

                default: rd_data <= 32'b0;

            endcase
        end

    end

    assign counter_en=(wen && sel && (addr==ADDR1)) ? wr_data[0]:reg1[0];

    // counter IP
    
    counter inst1(.clk(clk),.rst(rst),.en(counter_en),.count_out(w_count_out));

endmodule