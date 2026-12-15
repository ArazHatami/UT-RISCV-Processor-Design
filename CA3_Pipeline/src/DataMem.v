`timescale 1ns / 1ps
module DataMemory (
    input clk,
    input we,
    input [31:0] adr,
    input [31:0] write_data,
    output [31:0] read_data
);
    reg [31:0] mem [0:63];

    integer i;
    initial begin
        for (i = 0; i < 64; i = i + 1)
            mem[i] = 32'b0;
    end

    always @(posedge clk) begin
        if (we)
            mem[adr[31:2]] <= write_data;
    end
    
    assign read_data = mem[adr[31:2]];
endmodule