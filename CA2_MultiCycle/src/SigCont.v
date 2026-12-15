`timescale 1ns / 1ps

module controller (
    input  wire        clk,
    input  wire        rst,
    input  wire [6:0]  op,
    input  wire [2:0]  funct3,
    input  wire [6:0]  funct7,
    input  wire        Zero,
    input  wire        Lt,

    output wire [1:0]  ImmSrc,
    output wire [2:0]  ALUop,
    output wire        ALUSrc,
    output wire        MemWrite,
    output wire  [1:0] ResultSrc,
    output wire        RegWrite,
    output wire        PCSrc,
    output wire         IR_write,
    output wire         OLDPC_write,
    output wire   [1:0] ALU_SRC_A,
    output wire   [1:0] ALU_SRC_B,
    output wire         AdrSrc
);

    wire [1:0] ALUopSel;
    wire Branch;
    Main_Controller main_controller (
        .clk(clk),
        .rst(rst),
        .op(op),
        .funct3(funct3),
        .func7(funct7),
        .Zero(Zero),
        .Lt(Lt),

        .ImmSrc(ImmSrc),
        .ALUopSel(ALUopSel),
        .MemWrite(MemWrite),
        .ResultSrc(ResultSrc),
        .RegWrite(RegWrite),
        .PCSrc(PCSrc),
        .wdregSrc(),
        .IR_write(IR_write),
        .OLDPC_write(OLDPC_write),
        .ALU_SRC_A(ALU_SRC_A),
        .ALU_SRC_B(ALU_SRC_B),
        .AdrSrc(AdrSrc),
        .branch(Branch)
    );

    ALU_Controller alu_contorller (
        .funct3(funct3),
        .funct7(funct7),
        .ALUopSel(ALUopSel),
        .branch(Branch),
        .ALUop(ALUop)
    );

endmodule