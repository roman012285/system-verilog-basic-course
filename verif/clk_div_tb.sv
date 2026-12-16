module clk_div_tb();

logic Clk;
logic Rst;
logic ClkOut;

parameter CLK_PERIOD = 10;

clk_div clk_div
(
    .Clk(Clk),
    .Rst(Rst),
    .ClkOut(ClkOut)
);

initial Clk = 0;
always #(CLK_PERIOD/2) Clk = ~Clk;

initial begin: main_tb
    Rst = 1;
    #(2*CLK_PERIOD)

    Rst = 0;
    #(30*CLK_PERIOD)

    $display("simulation finished");
    
    $finish();
end

parameter V_TIMEOUT = 1000;
initial begin: timeout_block
    #V_TIMEOUT
    $finish();
end

endmodule
