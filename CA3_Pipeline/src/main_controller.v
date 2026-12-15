module Main_Controller (
    input  wire [6:0] op,
    input  wire [2:0] funct3,
    input  wire       Zero,
    input  wire       Lt,

    output reg  [1:0] ImmSrc,
    output reg  [1:0] ALUopSel,
    output reg        ALUSrc,
    output reg        MemWrite,
    output reg        ResultSrc,
    output reg        Srd,
    output reg        RegWrite,
    output reg        PCSrc,
    output reg        RO
);

    localparam OP_R    = 7'b0110011,
               OP_I_L  = 7'b0000011,
               OP_I_A  = 7'b0010011,
               OP_JALR = 7'b1100111,
               OP_SW   = 7'b0100011,
               OP_JAL  = 7'b1101111,
               OP_B    = 7'b1100011;

    always @(*) begin

        ImmSrc    = 2'b00;
        ALUopSel  = 2'b00;
        ALUSrc    = 1'b0;
        MemWrite  = 1'b0;
        ResultSrc = 1'b0;
        Srd       = 1'b0;
        RegWrite  = 1'b0;
        PCSrc     = 1'b0;
        RO        = 1'b0;

        case (op)

            OP_R: begin
                ALUopSel = 2'b11;
                RegWrite = 1'b1;
            end

            OP_I_L: begin
                ALUSrc    = 1'b1;
                ResultSrc = 1'b1;
                RegWrite  = 1'b1;
            end

            OP_I_A: begin
                ALUSrc   = 1'b1;
                ALUopSel = 2'b10;
                RegWrite = 1'b1;
            end

            OP_JALR: begin
                ALUSrc   = 1'b1;
                Srd      = 1'b1;
                RegWrite = 1'b1;
                RO       = 1'b1;
				PCSrc    = 1'b1;

            end

            OP_SW: begin
                ImmSrc   = 2'b01;
                ALUSrc   = 1'b1;
                MemWrite = 1'b1;
            end

            OP_JAL: begin
                ImmSrc   = 2'b10;
                Srd      = 1'b1;
                RegWrite = 1'b1;
                PCSrc    = 1'b1;
            end

            OP_B: begin
                ImmSrc   = 2'b11;
                ALUopSel = 2'b01;

                case (funct3)
                    3'b000: PCSrc = Zero;
                    3'b001: PCSrc = ~Zero;
                    3'b100: PCSrc = Lt;
                    3'b101: PCSrc = ~Lt;
                    default: PCSrc = 1'b0;
                endcase
            end

        endcase
    end

endmodule
