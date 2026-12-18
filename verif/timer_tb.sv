module timer_tb();

logic clk;
logic Rst;
logic Tick;

localparam CLK_PERIOD = 10;
localparam N          = 9;

timer #(.CYC_NUM_CNT(N)) timer_inst
(
    .Clock (clk),
    .Rst   (Rst),
    .Tick  (Tick)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);
    clk = ~clk;
end

initial begin: main_logic
    Rst = 1;
    #(5*CLK_PERIOD)

    Rst = 0;
    #(6*N*CLK_PERIOD)  // expect Tick every N cycles

    $display("simulation done");
    $finish();
end

parameter V_TIMEOUT = (100*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
