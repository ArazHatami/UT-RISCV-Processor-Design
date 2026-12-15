`timescale 1ns / 1ps
module DataMemory (
    input clk,
    input we,
    input [31:0] adr,
    input [31:0] write_data,
    output [31:0] read_data
);
    reg [31:0] mem [0:256];

    initial begin
        $readmemh("tb/test.mem", mem);
    end

    always @(posedge clk) begin
        if (we)
            mem[adr[31:2]] <= write_data;
    end
    
    assign read_data = mem[adr[31:2]];
endmodule