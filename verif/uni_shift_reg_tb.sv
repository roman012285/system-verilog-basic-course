/********************************************************
// universal shift reg
//
// 4 bits universal shift register with a 3 bits operation select (S).
// Priority: Rst > Load > S
//
//   Rst  = 1  -> reset, output = 0
//   Load = 1  -> load the register with the input value
//
//   S (Rst = 0, Load = 0):
//   S = 0 -> logical shift left      (a 0 enters from the right)
//            0110 -> 1100 -> 1000
//   S = 1 -> logical shift right     (a 0 enters from the left)
//            1011 -> 0101 -> 0010
//   S = 2 -> arithmetic shift right  (the MSB / sign bit is kept)
//            1101 -> 1110
//   S = 3 -> rotate left             (the MSB goes around to the LSB)
//            1011 -> 0111 -> 1110
//   S = 4 -> rotate right            (the LSB goes around to the MSB)
//            1011 -> 1101
//   S = 5, 6, 7 -> hold, the register keeps its value
//*********************************************************/
module uni_shift_reg_tb();


logic       clk;
logic       RstQ100H;
logic       LoadQ100H;
logic [2:0] SelQ100H;
logic [3:0] LoadDataInQ100H;
logic [3:0] DataOutQ101H;

localparam CLK_PERIOD = 10;

uni_shift_reg uni_shift_reg_inst
(
    .Clock           (clk),
    .RstQ100H        (RstQ100H),
    .LoadQ100H       (LoadQ100H),
    .SelQ100H        (SelQ100H),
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
    RstQ100H = 1;
    #(5*CLK_PERIOD + 4)

    RstQ100H  = 0;
    LoadQ100H = 1;
    LoadDataInQ100H = 4'b1011;  // 1011
    #(3*CLK_PERIOD)

    LoadQ100H = '0;
    SelQ100H  = 3'b000; // 1100
    #(2*CLK_PERIOD)

    SelQ100H  = 3'b010; // 1110
    #(1*CLK_PERIOD)

    SelQ100H  = 3'b001; // 0111
    #(1*CLK_PERIOD)

    SelQ100H  = 3'b011; //  1110
    #(1*CLK_PERIOD)

    SelQ100H  = 3'b100; // 0111
    #(1*CLK_PERIOD)

    $display("simulation finished");
    $finish();


end

parameter V_TIMEOUT = (100*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
