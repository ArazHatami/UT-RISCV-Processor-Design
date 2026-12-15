`timescale 1ns / 1ps
module Processor_Top (
    input wire clk, rst
);

    wire [31:0] pc, instr, DMem_rd, DMem_wd, DMem_addr;
    wire        MemWrite;

    InstMemory Inst_Mem (pc, instr);

    DataMemory Data_Mem (clk, MemWrite, DMem_addr, DMem_wd, DMem_rd);

    RISC_V cpu (clk, rst, instr, DMem_rd, pc, DMem_wd, DMem_addr, MemWrite);

endmodule
