`timescale 1ns / 1ps

module PC_BLOCk (
    input clk,
    input rst,
    input [31:0] next_pc,
    input pc_en, 
    output reg [31:0] pc
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'b0;
        else if(pc_en)
            pc <= next_pc;
    end
endmodule