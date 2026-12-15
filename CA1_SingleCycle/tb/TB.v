`timescale 1ns / 1ps

module tb_SingleCycleCPU;

    reg clk;
    reg rst;

    SingleCycleProcessor DUT (
        .clk(clk),
        .rst(rst)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst = 1;
        
        #20;

        rst = 0;

        #100000;

        $stop;
    end

endmodule
