`timescale 1ns / 1ps

module PipelineProcessor (
    input clk,
    input rst
);

	wire [31:0] Ex_Rd_MUX, S_Mem_MUX;
	wire [31:0] Mem_RD_M, Mem_RD_W;
	wire [31:0] ALU_o_E, ALU_o_M, ALU_o_W;
	wire [31:0] RD1, RD2, RD1_D, RD1_E, RD2_D, RD2_E, RD2_M;
	wire [31:0] InsMem_F, InsMem_D;
	wire [31:0] PC_F, PC_D, PC_E;
	wire [31:0] Ext_PC_add, R_PC_MUX, PC_MUX, Res_MUX, RO_o;
	wire [31:0] ImmExt_D, ImmExt_E;
	wire [31:0] PC_add_Imm, PC_add_Imm_M, PC_add_Imm_W, next_pc;

	wire [31:0] PC4_F, PC4_D, PC4_E, PC4_M, PC4_W;
	wire [4:0] r1_D, r1_E, r2_D, r2_E;
	wire [4:0] reg_w_D, reg_w_E, reg_w_M, reg_w_W;
	wire [24:0] imm;
	wire Zero, Lt;
	wire Srd_D, Srd_E, Srd_M, Srd_W;
	wire RO_D, RO_E, RO_M, RO_W;
	wire Lt_D, Lt_E, Lt_M, Lt_W;
	wire ALUSrc_D, ALUSrc_E, ALUSrc_M, ALUSrc_W;
	wire MemWrite_D, MemWrite_E, MemWrite_M, MemWrite_W;
	wire PCSrc_from_func3;
	wire RegWrite_D, RegWrite_E, RegWrite_M, RegWrite_W;
	wire ResultSrc_D, ResultSrc_E, ResultSrc_M, ResultSrc_W;
	wire DE_clr, FD_clr, PC_en, FD_en;
	wire PCSrc, PCSrc_D, PCSrc_E;
	wire use_zero_lt_D, use_zero_lt_E;
	wire [2:0] ALUFunc_D, ALUFunc_E;
	wire [1:0] Forward_AE, Forward_BE;

	wire [1:0] ImmSrc;
	wire [6:0] op;
 	wire [6:0] func7;
	wire [2:0] func3, func3_E;
	
	PC_BLOCk pc(clk, rst, PC_en, next_pc, PC_F);
	InstMemory ins_mem(PC_F, InsMem_F);
	MUX_32bit npc(PC4_F, RO_o, PCSrc, next_pc);
	assign PC4_F = PC_F + 4;
	register_en_clr InsMem_FD(clk, FD_en, FD_clr, InsMem_F, InsMem_D);
	register_en_clr PC_FD(clk, FD_en, FD_clr, PC_F, PC_D);
	register_en_clr PC4_FD(clk, FD_en, FD_clr, PC4_F, PC4_D);
	
	assign imm = InsMem_D[31:7];
	assign r1_D = InsMem_D[19:15];
	assign r2_D = InsMem_D[24:20];
	assign reg_w_D = InsMem_D[11:7];
	assign op = InsMem_D[6:0];
  	assign func3 = InsMem_D[14:12];
	assign func7 = InsMem_D[31:25];
	assign use_zero_lt_D = (op == 7'b1100011);
	
	RegFile rf(clk, RegWrite_W, r1_D, r2_D, reg_w_W, S_Mem_MUX, RD1_D, RD2_D);
	IM_EXT imm_ext(imm, ImmSrc, ImmExt_D);
	controller u_controller (
        clk,rst,op,func3,func7, Zero,Lt,ImmSrc,ALUFunc_D,
        ALUSrc_D,MemWrite_D,ResultSrc_D,Srd_D,RegWrite_D,PCSrc_D,RO_D
    );

	register_clr RD1_DE(clk, DE_clr, RD1_D, RD1_E);
	register_clr RD2_DE(clk, DE_clr, RD2_D, RD2_E);
	register_clr Imm_Ext_DE(clk, DE_clr, ImmExt_D, ImmExt_E);
	register_clr reg_w_DE(clk, DE_clr, reg_w_D, reg_w_E);
	register_clr r1_DE(clk, DE_clr, r1_D, r1_E);
	register_clr r2_DE(clk, DE_clr, r2_D, r2_E);
	register_clr PC4_DE(clk, DE_clr, PC4_D, PC4_E);
	register_clr PC_DE(clk, DE_clr, PC_D, PC_E);
	register_clr_2bit func3_DE(clk, DE_clr, func3, func3_E);
	register_clr_1bit PCSrc_DE(clk, DE_clr, PCSrc_D, PCSrc_E);
	register_clr_1bit use_zero_lt_DE(clk, DE_clr, use_zero_lt_D, use_zero_lt_E);

	register_clr_1bit Srd_DE(clk, DE_clr, Srd_D, Srd_E);
	register_clr_1bit RO_DE(clk, DE_clr, RO_D, RO_E);
	register_clr_1bit RegWrite_DE(clk, DE_clr, RegWrite_D, RegWrite_E);
	register_clr_1bit ALUSrc_DE(clk, DE_clr, ALUSrc_D, ALUSrc_E);
	register_clr_1bit MemWrite_DE(clk, DE_clr, MemWrite_D, MemWrite_E);
	register_clr_1bit ResultSrc_DE(clk, DE_clr, ResultSrc_D, ResultSrc_E);
	register_clr_2bit ALU_func_DE(clk, DE_clr, ALUFunc_D, ALUFunc_E);

	MUX_32bit_3in ALU_A_3in(RD1_E, S_Mem_MUX, ALU_o_M, Forward_AE, RD1);
	MUX_32bit_3in ALU_B_3in(RD2_E, S_Mem_MUX, ALU_o_M, Forward_BE, RD2);
	ALU alu(RD1, Ex_Rd_MUX, ALUFunc_E, ALU_o_E, Zero, Lt);
	assign PC_add_Imm = PC_E + ImmExt_E;
	MUX_32bit imm_rd2 (RD2, ImmExt_E, ALUSrc_E, Ex_Rd_MUX);
	register reg_w_EM(clk, reg_w_E, reg_w_M);
	register ALU_o_EM(clk, ALU_o_E, ALU_o_M);
	register PC4_EM(clk, PC4_E, PC4_M);
	register RD2_EM(clk, RD2, RD2_M);
	register PC_add_Imm_EM(clk, PC_add_Imm, PC_add_Imm_M);
	assign PCSrc_from_func3 = (func3_E == 3'b000) ? Zero :
                          (func3_E == 3'b001) ? ~Zero :
                          (func3_E == 3'b100) ? Lt :
                          (func3_E == 3'b101) ? ~Lt :
                          1'b0;
	assign PCSrc = (use_zero_lt_E === 1'b1) ? PCSrc_from_func3 : 
               (use_zero_lt_E === 1'b0) ? PCSrc_E : 
               1'b0;
	register_1bit Srd_EM(clk, Srd_E, Srd_M);
	register_1bit RO_EM(clk, RO_E, RO_M);
	register_1bit RegWrite_EM(clk, RegWrite_E, RegWrite_M);
	register_1bit MemWrite_EM(clk, MemWrite_E, MemWrite_M);
	register_1bit ResultSrc_EM(clk, ResultSrc_E, ResultSrc_M);


	DataMemory data_mem(clk, MemWrite_M, ALU_o_M, RD2_M, Mem_RD_M);
	register ALU_o_MW(clk, ALU_o_M, ALU_o_W);
	register Mem_RD_MW(clk, Mem_RD_M, Mem_RD_W);
	register reg_w_MW(clk, reg_w_M, reg_w_W);
	register PC4_MW(clk, PC4_M, PC4_W);
	register_1bit Srd_MW(clk, Srd_M, Srd_W);
	register_1bit RO_MW(clk, RO_M, RO_W);
	register_1bit RegWrite_MW(clk, RegWrite_M, RegWrite_W);
	register_1bit ResultSrc_MW(clk, ResultSrc_M, ResultSrc_W);
	register PC_add_Imm_MW(clk, PC_add_Imm_M, PC_add_Imm_W);
	
	MUX_32bit datamem_alu(ALU_o_W, Mem_RD_W, ResultSrc_W, Res_MUX);
	MUX_32bit srd(Res_MUX, PC4_W, Srd_W, S_Mem_MUX);
	MUX_32bit ro(PC_add_Imm, Res_MUX, RO_W, RO_o);

	HazardUnit hazard_unit(r1_E, r2_E, reg_w_M, reg_w_W, r1_D, r2_D,
							reg_w_E, RegWrite_M, RegWrite_W, ResultSrc_E, PCSrc,
							Forward_AE, Forward_BE, PC_en, FD_en, FD_clr, DE_clr);

	
endmodule