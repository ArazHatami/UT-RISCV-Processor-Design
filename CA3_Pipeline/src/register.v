module register (
    input         clk,
    input  [31:0] w_in,
    output reg [31:0] w_out
);
    always @(posedge clk) begin
        w_out <= w_in;
    end
endmodule

module register_1bit (
    input  clk,
    input  w_in,
    output reg w_out
);
    always @(posedge clk) begin
        w_out <= w_in;
    end
endmodule