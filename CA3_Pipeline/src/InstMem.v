`timescale 1ns / 1ps

module InstMemory (
    input [31:0] adr,
    output [31:0] rd
);
    reg [31:0] mem [0:255];

    initial begin
        $readmemh("tb/program.mem", mem);
    end

    assign rd = mem[adr[31:2]];
    
endmodule