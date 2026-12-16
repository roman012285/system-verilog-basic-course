module en_dff_tb();


logic       clk;
logic       EnQ100H;
logic [3:0] DataQ100H;
logic [3:0] DataQ101H;

localparam CLK_PERIOD = 10;

en_dff en_dff
(
    .clk(clk),
    .DataQ100H(DataQ100H),
    .EnQ100H(EnQ100H),
    .DataQ101H(DataQ101H)
);

// clk generation - rising edges at 5, 15, 25, 35 ...
initial clk = 0;
always begin
    #(CLK_PERIOD/2);
    clk = ~clk;
end

// print every change of the inputs / output
initial $monitor("t=%0t clk=%b En=%b D=%h Q=%h", $time, clk, EnQ100H, DataQ100H, DataQ101H);

initial begin
    // ------------------------------------------------------------------
    // 1. Power-up with En=0: no reset, so Q stays 'x over the edge @5
    //    An enable flop with no reset has no known value until it loads.
    // ------------------------------------------------------------------
    EnQ100H   = 0;      // 0
    DataQ100H = 4'hA;   // edge @5 -> Q = x

    // ------------------------------------------------------------------
    // 2. First enable: Q loads
    // ------------------------------------------------------------------
    #14;
    EnQ100H = 1;        // 14 - edge @15 -> Q = A

    // ------------------------------------------------------------------
    // 3. Normal operation (En=1 acts like a plain dff)
    // ------------------------------------------------------------------
    #10;
    DataQ100H = 4'h5;   // 24 - edge @25 -> Q = 5

    // ------------------------------------------------------------------
    // 4. En=0: Q HOLDS over several edges while D keeps changing
    // ------------------------------------------------------------------
    #10;
    EnQ100H   = 0;      // 34
    DataQ100H = 4'h3;   //      edge @35 -> Q = 5 (hold)
    #10;
    DataQ100H = 4'h9;   // 44 - edge @45 -> Q = 5 (hold)

    // ------------------------------------------------------------------
    // 5. Enable pulse with no clock edge in it: ignored
    // ------------------------------------------------------------------
    #3;
    EnQ100H = 1;        // 47
    #3;
    EnQ100H = 0;        // 50 - pulse gone before edge @55

    // ------------------------------------------------------------------
    // 6. Enable for exactly one edge: Q loads once, then holds
    //    (this is how a "load" strobe works)
    // ------------------------------------------------------------------
    #4;
    EnQ100H   = 1;      // 54
    DataQ100H = 4'hC;
    #2;
    EnQ100H = 0;        // 56 - edge @55 caught it -> Q = C
    #8;
    DataQ100H = 4'hE;   // 64 - edge @65 -> Q = C (hold)

    // ------------------------------------------------------------------
    // 7. D glitches between edges while En=1: only the value AT the
    //    edge matters
    // ------------------------------------------------------------------
    #4;
    EnQ100H   = 1;      // 68
    DataQ100H = 4'h1;
    #3;
    DataQ100H = 4'h2;   // 71
    #3;
    DataQ100H = 4'h6;   // 74 - edge @75 -> Q = 6 (1 and 2 never seen)

    // ------------------------------------------------------------------
    // 8. En falls on the same time as the clock edge: a race!
    //    En is a data-path input (it drives a mux in front of D),
    //    so in hardware this is a setup/hold violation.
    //    Sim result: Q = 8 or 6.
    // ------------------------------------------------------------------
    #10;
    DataQ100H = 4'h8;   // 84
    #1;
    EnQ100H = 0;        // 85 - same time as edge @85 -> Q = ?
    #1;
    $display("t=%0t scenario 8 (enable dropped on edge): Q=%h", $time, DataQ101H);

    #CLK_PERIOD;        // edge @95 -> Q holds
    #1;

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
