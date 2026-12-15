`timescale 1ns / 1ps
module register_write_en (
    input clk,
    input reset,
    input reg_write,
    input [31:0] in,
    output reg [31:0] out
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            out <= 32'b0;
        else if (reg_write)
            out <= in;
    end
endmodule