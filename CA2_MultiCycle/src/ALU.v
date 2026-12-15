`timescale 1ns / 1ps

module ALU (
    input  signed [31:0] a,
    input  signed [31:0] b,
    input  [2:0] alu_op,
    output reg signed [31:0] y,
    output zero,
    output slt_out 
);

    assign zero = (y == 32'b0);
    assign slt_out = (y < 0);

    always @(*) begin
        case (alu_op)
            3'b000: y = a + b;               
            3'b001: y = a - b;                    
            3'b010: y = a & b;                  
            3'b011: y = a | b;                       
            3'b100: y = a ^ b;                        
            3'b101: y = (a < b) ? 32'sd1 : 32'sd0;
            default: y = 32'sd0;
        endcase
    end

endmodule
