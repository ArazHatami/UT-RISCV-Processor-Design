`timescale 1ns / 1ps

module HazardUnit (
    input wire [4:0] Rs1E, Rs2E, RdM, RdW, Rs1D, Rs2D, RdE,
    input wire RegWriteM, RegWriteW, ResultSrcE, PCSrcE,
    output reg [1:0] ForwardAE, ForwardBE,
    output wire StallF, StallD, FlushD, FlushE
);

    always @(*) begin

        ForwardAE = 2'b00;
        ForwardBE = 2'b00;

        if (RegWriteM !== 1'bx && RegWriteM !== 1'bz && 
            RdM !== 5'bx && RdM !== 5'bz && 
            Rs1E !== 5'bx && Rs1E !== 5'bz) begin
            
            if (RegWriteM && (RdM != 5'b0) && (RdM == Rs1E))
                ForwardAE = 2'b10;
            else if (RegWriteW !== 1'bx && RegWriteW !== 1'bz && 
                     RdW !== 5'bx && RdW !== 5'bz && 
                     RegWriteW && (RdW != 5'b0) && (RdW == Rs1E))
                ForwardAE = 2'b01;
        end
        
        if (RegWriteM !== 1'bx && RegWriteM !== 1'bz && 
            RdM !== 5'bx && RdM !== 5'bz && 
            Rs2E !== 5'bx && Rs2E !== 5'bz) begin
            
            if (RegWriteM && (RdM != 5'b0) && (RdM == Rs2E))
                ForwardBE = 2'b10;
            else if (RegWriteW !== 1'bx && RegWriteW !== 1'bz && 
                     RdW !== 5'bx && RdW !== 5'bz && 
                     RegWriteW && (RdW != 5'b0) && (RdW == Rs2E))
                ForwardBE = 2'b01;
        end
    end

    wire load_use_hazard;
    assign load_use_hazard = (ResultSrcE !== 1'bx && ResultSrcE !== 1'bz && 
                              RdE !== 5'bx && RdE !== 5'bz && 
                              Rs1D !== 5'bx && Rs1D !== 5'bz && 
                              Rs2D !== 5'bx && Rs2D !== 5'bz) ?
                              (ResultSrcE && (RdE != 5'b0) && ((RdE == Rs1D) || (RdE == Rs2D))) : 
                              1'b0;

    wire PCSrcE_valid;
    assign PCSrcE_valid = (PCSrcE !== 1'bx && PCSrcE !== 1'bz) ? PCSrcE : 1'b0;

    assign StallF = (load_use_hazard === 1'b1) ? 1'b1 : 1'b0;
    assign StallD = (load_use_hazard === 1'b1) ? 1'b1 : 1'b0;
    assign FlushD = (PCSrcE_valid === 1'b1) ? 1'b1 : 1'b0;
    assign FlushE = (load_use_hazard === 1'b1) || (PCSrcE_valid === 1'b1) ? 1'b1 : 1'b0;

endmodule