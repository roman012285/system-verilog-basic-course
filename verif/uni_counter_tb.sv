module uni_counter_tb();


logic       clk;
logic       RstQ100H;
logic       UpQ100H;
logic       LoadQ100H;
logic [3:0] LoadDataInQ100H;
logic [3:0] DataOutQ101H;

localparam CLK_PERIOD = 10;

uni_counter uni_counter_inst
(
    .Clock           (clk),
    .RstQ100H        (RstQ100H),
    .UpQ100H         (UpQ100H),
    .LoadQ100H       (LoadQ100H),
    .LoadDataInQ100H (LoadDataInQ100H),
    .DataOutQ101H    (DataOutQ101H)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);  // 0, 5 , 15, 20
    clk = ~clk;
end

initial begin
    // inputs change 1 ns before the rising edge (4, 14, 24, ...)
    RstQ100H        = 0;
    UpQ100H         = 1;
    LoadQ100H       = 0;
    LoadDataInQ100H = '0;
    #(CLK_PERIOD/2-1); // 4

    // reset
    RstQ100H = 1;
    #(2*CLK_PERIOD);
    RstQ100H = 0;

    // count up past the wrap 15 -> 0
    UpQ100H = 1;
    #(18*CLK_PERIOD);

    // count down past the wrap 0 -> 15
    UpQ100H = 0;
    #(18*CLK_PERIOD);

    // load 10, then count up
    LoadDataInQ100H = 4'd10;
    LoadQ100H       = 1;
    #(CLK_PERIOD);
    LoadQ100H       = 0;
    UpQ100H         = 1;
    #(4*CLK_PERIOD);

    // load 3, then count down
    LoadDataInQ100H = 4'd3;
    LoadQ100H       = 1;
    #(CLK_PERIOD);
    LoadQ100H       = 0;
    UpQ100H         = 0;
    #(5*CLK_PERIOD);

    // reset has priority over load
    LoadDataInQ100H = 4'd7;
    LoadQ100H       = 1;
    RstQ100H        = 1;
    #(CLK_PERIOD);
    LoadQ100H       = 0;
    RstQ100H        = 0;
    #(2*CLK_PERIOD);

    $finish();

end

parameter V_TIMEOUT = (100*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
