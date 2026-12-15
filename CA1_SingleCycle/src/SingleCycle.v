`timescale 1ns / 1ps

module SingleCycleProcessor (
    input clk,
    input rst
);
	wire [31:0] PC, RD1, RD2, ALU_o, Ex_Rd_MUX, Mem_RD, S_Mem_MUX, InsMem;
	wire [31:0] Ext_PC_add, R_PC_MUX, PC_MUX, Res_MUX, ImmExt, RO_o;
	wire [31:0] PC4, PC_add_Imm, next_pc;
	wire [4:0] r1, r2, reg_w;
	wire [24:0] imm;
	wire Zero, PCSrc, RegWrite, ALUSrc, MemWrite, ResultSrc;
	wire Srd, RO, Lt;
	wire [1:0] ImmSrc;
	wire [2:0] ALUFunc;
	wire [6:0] op;
 	wire [6:0] func7;
	wire [2:0] func3;
	assign imm = InsMem[31:7];
	assign r1 = InsMem[19:15];
	assign r2 = InsMem[24:20];
	assign reg_w = InsMem[11:7];
	assign op = InsMem[6:0];
  	assign func3 = InsMem[14:12];
	assign func7 = InsMem[31:25];
	RegFile rf(clk, RegWrite, r1, r2, reg_w, S_Mem_MUX, RD1, RD2);
	MUX_32bit imm_rd2 (RD2, ImmExt, ALUSrc, Ex_Rd_MUX);
	IM_EXT imm_ext(imm, ImmSrc, ImmExt);
	ALU alu(RD1, Ex_Rd_MUX, ALUFunc, ALU_o, Zero, Lt);
	DataMemory data_mem(clk, MemWrite, ALU_o, RD2, Mem_RD);
	MUX_32bit datamem_alu(ALU_o, Mem_RD, ResultSrc, Res_MUX);
	assign PC4 = PC + 4;
	MUX_32bit srd(Res_MUX, PC4, Srd, S_Mem_MUX);
	assign PC_add_Imm = PC + ImmExt;
	MUX_32bit ro(PC_add_Imm, Res_MUX, RO, RO_o);
	MUX_32bit npc(PC4, RO_o, PCSrc, next_pc);
	PC_BLOCk pc(clk, rst, next_pc, PC);
	InstMemory ins_mem(PC, InsMem);
    controller u_controller (
        clk,rst,op,func3,func7, Zero,Lt,ImmSrc,ALUFunc,
        ALUSrc,MemWrite,ResultSrc,Srd,RegWrite,PCSrc,RO
    );
	
endmodule