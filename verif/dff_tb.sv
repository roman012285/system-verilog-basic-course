module dff_tb();


logic clk;
logic DataQ100H;
logic DataQ101H;

localparam CLK_PERIOD = 10;

dff dff_tb
(
    .clk(clk),
    .DataQ100H(DataQ100H),
    .DataQ101H(DataQ101H) 

);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);  // 0, 5 , 15, 20
    clk = ~clk;
end

initial begin
    #(CLK_PERIOD/2-1) //start the data #1 before rising edge
    DataQ100H = 1;  // 4

    #CLK_PERIOD;
    DataQ100H = 0; //14

    #CLK_PERIOD;
    DataQ100H = 0; //24

    #CLK_PERIOD;
    DataQ100H = 0; //34

    #CLK_PERIOD;
    DataQ100H = 1;

    $display("simulation finished successfully");
    $finish();

end

parameter V_TIMEOUT = 200;
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule