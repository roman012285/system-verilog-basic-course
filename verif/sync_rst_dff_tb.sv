module sync_rst_dff_tb();


logic       clk;
logic       Rst;
logic [3:0] DataQ100H;
logic [3:0] DataQ101H;

localparam CLK_PERIOD = 10;

sync_rst_dff sync_rst_dff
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
    // 1. Reset at power-up: Q stays 'x until the first clock edge @5
    //    (async version: Q = 0 already at t=0)
    // ------------------------------------------------------------------
    Rst       = 1;      // 0
    DataQ100H = 4'hA;   // edge @5 -> Q = 0

    // ------------------------------------------------------------------
    // 2. Reset held over a clock edge, released mid-cycle
    // ------------------------------------------------------------------
    #12;
    Rst = 0;            // 12 - edge @15 -> Q = A

    // ------------------------------------------------------------------
    // 3. Normal operation
    // ------------------------------------------------------------------
    #12;
    DataQ100H = 4'h5;   // 24 - edge @25 -> Q = 5

    // ------------------------------------------------------------------
    // 4. Short reset pulse with no clock edge in it: IGNORED, Q stays 5
    //    (async version: Q cleared immediately at 28)
    // ------------------------------------------------------------------
    #4;
    Rst = 1;            // 28 - Q stays 5
    #3;
    Rst = 0;            // 31 - pulse gone before edge @35
    #3;
    DataQ100H = 4'h3;   // 34 - edge @35 -> Q = 3

    // ------------------------------------------------------------------
    // 5. Reset between edges: Q clears only at the NEXT edge
    // ------------------------------------------------------------------
    #4;
    Rst = 1;            // 38 - Q stays 3 ...
                        // edge @45 -> Q = 0

    // ------------------------------------------------------------------
    // 6. Data changes while in reset: none of it reaches Q
    // ------------------------------------------------------------------
    #6;
    DataQ100H = 4'hF;   // 44 - edge @45 -> Q = 0
    #10;
    DataQ100H = 4'hC;   // 54 - edge @55 -> Q = 0
    #10;
    Rst = 0;            // 64 - released 1 before edge @65 -> Q = C

    // ------------------------------------------------------------------
    // 7. Reset rises on the same time as the clock edge: a race!
    //    Rst is just another data input here, so changing it on the edge
    //    is a setup/hold violation in hardware. Sim result: Q = 7 or 0.
    //    (async version: reset always wins)
    // ------------------------------------------------------------------
    #10;
    DataQ100H = 4'h7;   // 74
    #1;
    Rst = 1;            // 75 - same time as edge @75 -> Q = ?
    #1;
    $display("t=%0t scenario 7 (reset asserted on edge): Q=%h", $time, DataQ101H);
    #1;
    Rst = 0;            // 77 - edge @85 -> Q = 7

    // ------------------------------------------------------------------
    // 8. Narrow reset pulse that covers one edge: Q = 0 for exactly one
    //    clock cycle, then reloads
    // ------------------------------------------------------------------
    #17;
    Rst = 1;            // 94
    #2;
    Rst = 0;            // 96 - edge @95 caught it -> Q = 0
    #10;
    $display("t=%0t scenario 8 (one-edge pulse) after edge @105: Q=%h", $time, DataQ101H);
                        // edge @105 -> Q = 7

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
