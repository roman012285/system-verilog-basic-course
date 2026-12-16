module srr_4bits_tb();


logic clk;
logic Rst;
logic DataInQ100H;
logic DataOutQ100H;
logic DataOutQ101H;
logic DataOutQ102H;
logic DataOutQ103H;
logic DataOutQ104H;

localparam CLK_PERIOD = 10;

srr_4bits srr_4bits_inst
(
    .DataInQ100H  (DataInQ100H),
    .Rst          (Rst),
    .Clock        (clk),
    .DataOutQ100H (DataOutQ100H),
    .DataOutQ101H (DataOutQ101H),
    .DataOutQ102H (DataOutQ102H),
    .DataOutQ103H (DataOutQ103H),
    .DataOutQ104H (DataOutQ104H)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);  // 0, 5 , 15, 20
    clk = ~clk;
end

initial begin
    #(CLK_PERIOD/2-1); // 4
    Rst = 1;
    #(3*CLK_PERIOD)

    DataInQ100H = 0;  // 34
    Rst         = 0;
    #(4*CLK_PERIOD);

    DataInQ100H = 1;  //44
    #(4*CLK_PERIOD);

    DataInQ100H = 1;  //54
    #(4*CLK_PERIOD);

    DataInQ100H = 0;  //64
    #(5*CLK_PERIOD);

    $display("simulation finished successfully");
    $finish();

end

parameter V_TIMEOUT = (50*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule