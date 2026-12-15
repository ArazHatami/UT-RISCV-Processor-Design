module register_clr (
    input         clk,
    input         clr,
    input  [31:0] w_in,
    output reg [31:0] w_out
);
    always @(posedge clk) begin
        if (clr)
            w_out <= 32'b0;
        else 
            w_out <= w_in;
    end
endmodule

module register_clr_2bit (
    input        clk,
    input        clr,
    input [2:0]  w_in,
    output reg [2:0] w_out
);
    always @(posedge clk) begin
        if (clr)
            w_out <= 3'b0;
        else 
            w_out <= w_in;
    end
endmodule

module register_clr_1bit (
    input  clk,
    input  clr,
    input  w_in,
    output reg w_out
);
    always @(posedge clk) begin
        if (clr)
            w_out <= 1'b0;
        else 
            w_out <= w_in;
    end
endmodule