`timescale 1ns/1ns

module NextState (
    input  wire [5:0] ps,
    input  wire [6:0] opc,
    input  wire [6:0] func7,
    input  wire [2:0] func3,
    output reg  [5:0] ns
);
    localparam [5:0]
        IF    = 0,  ID    = 1,
        BEQ   = 2,  BNE   = 3,  BLT   = 4,  BGE   = 5,
        ADD1  = 6,  SUB1  = 7,  AND1  = 8,  OR1   = 9,  SLT1  = 10, RT2 = 11,
        ADDI1 = 12, ORI1  = 13, XORI1 = 14, SLTI1 = 15,
        JALR1 = 16, JALR2 = 17,
        LW1   = 18, LW2   = 19, LW3   = 20,
        JAL1  = 21, JAL2  = 22,
        SW1   = 23, SW2   = 24;

    always @(*) begin
        ns = IF;
        case (opc)
            7'b0110011: begin
                case (func3)
                    3'b000: ns = (func7 == 7'b0100000) ? SUB1 : ADD1;
                    3'b111: ns = AND1;
                    3'b110: ns = OR1;
                    3'b010: ns = SLT1;
                    default: ns = IF;
                endcase
            end
            7'b0010011: begin
                case (func3)
                    3'b000: ns = ADDI1;
                    3'b100: ns = XORI1;
                    3'b110: ns = ORI1;
                    3'b010: ns = SLTI1;
                    default: ns = IF;
                endcase
            end
            7'b1100011: begin
                case (func3)
                    3'b000: ns = BEQ;
                    3'b001: ns = BNE;
                    3'b100: ns = BLT;
                    3'b101: ns = BGE;
                    default: ns = IF;
                endcase
            end
            7'b0000011: ns = LW1;
            7'b0100011: ns = SW1;
            7'b1100111: ns = JALR1;
            7'b1101111: ns = JAL1;
            default:    ns = IF;
        endcase
    end

endmodule