module IM_EXT (
    input [31:7] i,
    input [1:0] f,
    output reg [31:0] im
);
    always @(f, i) begin
        im = 32'b0;
        case (f)
            2'b00: im = {{20{i[31]}}, i[31:20]};
            2'b01: im = {{20{i[31]}}, i[31:25], i[11:7]};
            2'b10: im = {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0};
            2'b11: im = {{19{i[31]}}, i[31], i[7], i[30:25], i[11:8], 1'b0};
            default: im = 32'b0;
        endcase
    end
endmodule