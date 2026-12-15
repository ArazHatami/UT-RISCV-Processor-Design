
`timescale 1ns/1ps

module Top(input  clk, input rst);

	wire [31:0] PC_out, OLDPC_out, MEMORY_out, IR_out, MDR_out, RF_A, RF_B, A_out;
	wire [31:0] B_out, ALU_out, MUXA_out, MUXB_out, MUX_ALU_out, IMM_out, MEM_ADR_out;
	wire [31:0] MUX_A_out, MUX_B_out, ALU_REG_out, A_REG_out, B_REG_out, RESULT_out;
	wire [4:0] r1, r2, reg_w;
	wire AdrSrc;
	wire [24:0] imm;
	wire Zero, PCSrc, RegWrite, ALUSrc, MemWrite;
	wire Srd, RO, Lt;
	wire [1:0] ImmSrc, ALU_SRC_A, ALU_SRC_B, ResultSrc;
	wire [2:0] ALUFunc;
	wire [6:0] op;
 	wire [6:0] func7;
	wire [2:0] func3;
	assign imm = IR_out[31:7];
	assign r1 = IR_out[19:15];
	assign r2 = IR_out[24:20];
	assign reg_w = IR_out[11:7];
	assign op = IR_out[6:0];
  	assign func3 = IR_out[14:12];
	assign func7 = IR_out[31:25];
	wire [31:0] PC_out_mux;
	wire IR_write, OLDPC_write;
	PC_BLOCk pc(clk, rst, RESULT_out, PCSrc, PC_out);
	DataMemory data_mem(clk, MemWrite, PC_out_mux, B_REG_out, MEMORY_out);
	MUX_32bit pc_out_mux(PC_out, RESULT_out, AdrSrc, PC_out_mux);
	register_write_en IR_reg(clk, rst, IR_write, MEMORY_out, IR_out);
	register_write MDR_reg(clk, rst, MEMORY_out, MDR_out);
	register_write_en OLD_reg(clk, rst, OLDPC_write, PC_out, OLDPC_out);

	register_write A_reg(clk, rst, A_out, A_REG_out);
	register_write B_reg(clk, rst, B_out, B_REG_out);

	RegFile rf(clk, RegWrite, r1, r2, reg_w, RESULT_out, A_out, B_out);
	MUX_32bit_3i A_mux(PC_out, OLDPC_out, A_REG_out, ALU_SRC_A, MUX_A_out);
	MUX_32bit_3i B_mux(B_REG_out, IMM_out, 32'd4, ALU_SRC_B, MUX_B_out);

	ALU alu(MUX_A_out, MUX_B_out, ALUFunc, ALU_out, Zero, Lt);
	IM_EXT imm_ext(imm, ImmSrc, IMM_out);
	register_write ALU_OUT_reg(clk, rst, ALU_out, ALU_REG_out);
	MUX_32bit_3i RES_mux(ALU_REG_out, ALU_out, MDR_out, ResultSrc, RESULT_out);


	
	
    controller u_controller (
    .clk(clk),
    .rst(rst),
    .op(op),
    .funct3(func3),
    .funct7(func7),
    .Zero(Zero),
    .Lt(Lt),

    .ImmSrc(ImmSrc),
    .ALUop(ALUFunc),
    .ALUSrc(ALUSrc),
    .MemWrite(MemWrite),
    .ResultSrc(ResultSrc),
    .RegWrite(RegWrite),
    .PCSrc(PCSrc),

    .IR_write(IR_write),
    .OLDPC_write(OLDPC_write),
    .ALU_SRC_A(ALU_SRC_A),
    .ALU_SRC_B(ALU_SRC_B),
    .AdrSrc(AdrSrc)
);


endmodule