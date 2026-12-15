module ALU_Controller (
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    input  wire [1:0] ALUopSel,
    input  wire       branch,
    output reg  [2:0] ALUop
);

    localparam ADD     = 3'b000,
               SUB     = 3'b001,
               AND_OP  = 3'b010,
               OR_OP   = 3'b011,
               XOR_OP  = 3'b100,
               SLT     = 3'b101,
               INVALID = 3'b111;

    always @(*) begin
        case (ALUopSel)

            2'b00:
                ALUop = ADD;

            2'b01:
                ALUop = SUB;

            2'b10: begin
                if (branch)
                    ALUop = SUB;
                else begin
                    case (funct3)
                        3'b000: ALUop = ADD;
                        3'b110: ALUop = OR_OP;
                        3'b100: ALUop = XOR_OP;
                        3'b010: ALUop = SLT;
                        default: ALUop = INVALID;
                    endcase
                end
            end

            2'b11:
                case (funct3)

                    3'b000:
                        case (funct7)
                            7'b0000000: ALUop = ADD;
                            7'b0100000: ALUop = SUB;
                            default:    ALUop = INVALID;
                        endcase

                    3'b111: ALUop = AND_OP;
                    3'b110: ALUop = OR_OP;
                    3'b100: ALUop = XOR_OP;
                    3'b010: ALUop = SLT;

                    default: ALUop = INVALID;

                endcase

            default:
                ALUop = INVALID;

        endcase
    end

endmodule