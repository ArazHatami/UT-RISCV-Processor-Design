module register_en_clr(
    input clk,
    input en,
    input clr,
    input [31: 0] w_in,
    output reg [31: 0] w_out
);
    always@(posedge clk)begin
        if(clr)
            w_out <= 32'd0;
        
        else if(~en)
            w_out <= w_in;
    
    end

endmodule