`timescale 1ns / 1ps
module RISC_V (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] instr,
    input  wire [31:0] data_rd,

    output wire [31:0] pc,
    output wire [31:0] data_wd,
    output wire [31:0] alu_addr,
    output wire        MemWrite
);

    wire [31:0] RD1, RD2, ALU_o, Ex_Rd_MUX, ImmExt, Res_MUX, S_Mem_MUX;
    wire [31:0] PC4, PC_add_Imm, next_pc, RO_o;
    wire [4:0]  r1, r2, reg_w;
    wire        Zero, PCSrc, RegWrite, ALUSrc, ResultSrc;
    wire        Srd, RO, Lt;
    wire [1:0]  ImmSrc;
    wire [2:0]  ALUFunc;
    wire [6:0]  op, func7;
    wire [2:0]  func3;

    assign r1    = instr[19:15];
    assign r2    = instr[24:20];
    assign reg_w = instr[11:7];
    assign op    = instr[6:0];
    assign func3 = instr[14:12];
    assign func7 = instr[31:25];

    wire [24:0] imm = instr[31:7];

    RegFile rf (clk, RegWrite, r1, r2, reg_w, S_Mem_MUX, RD1, RD2);

    IM_EXT imm_ext (imm, ImmSrc, ImmExt);

    MUX_32bit imm_rd2 (RD2, ImmExt, ALUSrc, Ex_Rd_MUX);

    ALU alu (RD1, Ex_Rd_MUX, ALUFunc, ALU_o, Zero, Lt);

    assign data_wd  = RD2;
    assign alu_addr = ALU_o;

    MUX_32bit datamem_alu (ALU_o, data_rd, ResultSrc, Res_MUX);

    assign PC4 = pc + 4;

    MUX_32bit srd (Res_MUX, PC4, Srd, S_Mem_MUX);

    assign PC_add_Imm = pc + ImmExt;

    MUX_32bit ro (PC_add_Imm, Res_MUX, RO, RO_o);

    MUX_32bit npc (PC4, RO_o, PCSrc, next_pc);

    PC_BLOCk pc_reg (clk, rst, next_pc, pc);

    controller u_controller (
        clk, rst, op, func3, func7, Zero, Lt,
        ImmSrc, ALUFunc, ALUSrc, MemWrite, ResultSrc, Srd, RegWrite, PCSrc, RO
    );

endmodule
