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
    output wire        ResultSrc,
    output wire        Srd,
    output wire        RegWrite,
    output wire        PCSrc,
    output wire        RO
);

    wire [1:0] ALUopSel;

    Main_Controller main_ctrl (
    op,
    funct3,
    Zero,
    Lt,
    ImmSrc,
    ALUopSel,
    ALUSrc,
    MemWrite,
    ResultSrc,
    Srd,
    RegWrite,
    PCSrc,
    RO
);

ALU_Controller alu_ctrl (
    funct3,
    funct7,
    ALUopSel,
    ALUop
);

endmodule