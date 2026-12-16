module async_rst_dff_tb();


logic       clk;
logic       Rst;
logic [3:0] DataQ100H;
logic [3:0] DataQ101H;

localparam CLK_PERIOD = 10;

async_rst_dff async_rst_dff
(
    .clk(clk),
    .DataQ100H(DataQ100H),
    .Rst(Rst),
    .DataQ101H(DataQ101H)
);

// clk generation - rising edges at 5, 15, 25, 35 ...
initial clk = 0;
always begin
    #(CLK_PERIOD/2);
    clk = ~clk;
end

// print every change of the inputs / output
initial $monitor("t=%0t clk=%b Rst=%b D=%h Q=%h", $time, clk, Rst, DataQ100H, DataQ101H);

initial begin
    // ------------------------------------------------------------------
    // 1. Reset at power-up: Q goes 'x -> 0 right away, no clock edge needed
    // ------------------------------------------------------------------
    Rst       = 1;      // 0
    DataQ100H = 4'hA;

    // ------------------------------------------------------------------
    // 2. Reset held over a clock edge: edge @5 is ignored, Q stays 0
    // ------------------------------------------------------------------
    #12;
    Rst = 0;            // 12 - release reset in the middle of the cycle
                        // edge @15 -> Q = A

    // ------------------------------------------------------------------
    // 3. Normal operation
    // ------------------------------------------------------------------
    #12;
    DataQ100H = 4'h5;   // 24 - edge @25 -> Q = 5

    // ------------------------------------------------------------------
    // 4. Async reset between edges: Q clears at 28, NOT at the next edge
    // ------------------------------------------------------------------
    #4;
    Rst = 1;            // 28 -> Q = 0 immediately

    // ------------------------------------------------------------------
    // 5. Short reset pulse with no clock edge in it - still clears Q
    // ------------------------------------------------------------------
    #3;
    Rst = 0;            // 31 - Q stays 0 until the next edge
    #3;
    DataQ100H = 4'h3;   // 34 - edge @35 -> Q = 3

    // ------------------------------------------------------------------
    // 6. Data changes while in reset: none of it reaches Q
    // ------------------------------------------------------------------
    #10;
    Rst       = 1;      // 44 -> Q = 0
    DataQ100H = 4'hF;   //      edge @45 ignored
    #10;
    DataQ100H = 4'hC;   // 54 - edge @55 ignored
    #10;
    Rst = 0;            // 64 - released 1 before edge @65 -> Q = C

    // ------------------------------------------------------------------
    // 7. Reset rises on the same time as the clock edge: reset wins
    //    (if (Rst) has priority, whichever event runs first)
    // ------------------------------------------------------------------
    #10;
    DataQ100H = 4'h7;   // 74
    #1;
    Rst = 1;            // 75 - same time as edge @75 -> Q = 0

    // ------------------------------------------------------------------
    // 8. Reset falls on the same time as the clock edge: a race!
    //    Sim result depends on event order (Q = 0 or 7).
    //    In hardware this is a recovery/removal violation -> metastability.
    //    Never release reset right on the clock edge.
    // ------------------------------------------------------------------
    #10;
    Rst = 0;            // 85 - same time as edge @85 -> Q = ?
    #1;
    $display("t=%0t scenario 8 (reset released on edge): Q=%h", $time, DataQ101H);

    #CLK_PERIOD;        // edge @95 -> Q = 7 for sure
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
