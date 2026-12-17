module series_detector_me_tb();

logic clk;
logic Rst;
logic DataIn;
logic DetectValid;

localparam CLK_PERIOD = 10;

logic State_tb, next_State_tb;

assign State_tb      = series_detector_me_inst.State;
assign next_State_tb = series_detector_me_inst.next_State;

series_detector_me series_detector_me_inst
(
    .Clock       (clk),
    .Rst         (Rst),
    .DataIn      (DataIn),
    .DetectValid (DetectValid)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);  // 0, 5 , 15, 20
    clk = ~clk;
end

initial begin: main_logic
    Rst = 1;
    #(10*CLK_PERIOD)

    Rst    = 0;
    DataIn = 0;
    #(10*CLK_PERIOD)

    DataIn = 1;
    #(CLK_PERIOD)  // SO

    DataIn = 0;
    #(CLK_PERIOD) // IDLE

    DataIn = 1;
    #(3*CLK_PERIOD) // SO, DetectValid = 1 while DataIn stays 1

    DataIn = 0;
    #(CLK_PERIOD)  // IDLE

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
