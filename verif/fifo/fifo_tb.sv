module fifo_tb();
import gen_package::*;

logic                   clk;
logic                   Rst_n;
logic                   WrEn;
t_fifo_data_width       WrData;
logic                   RdEn;
t_fifo_data_width       RdData;
logic                   Full;
logic                   Empty;
logic                   AlmostFull;
logic                   AlmostEmpty;
logic [$clog2(DEPTH):0] Count;
logic                   Overflow;
logic                   Underflow;

localparam CLK_PERIOD = 10;

fifo fifo_inst
(
    .Clk         (clk),
    .Rst_n       (Rst_n),
    .WrEn        (WrEn),
    .WrData      (WrData),
    .RdEn        (RdEn),
    .RdData      (RdData),
    .Full        (Full),
    .Empty       (Empty),
    .AlmostFull  (AlmostFull),
    .AlmostEmpty (AlmostEmpty),
    .Count       (Count),
    .Overflow    (Overflow),
    .Underflow   (Underflow)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);  // 0, 5 , 15, 20
    clk = ~clk;
end

// print the FIFO state in the middle of every cycle
always @(negedge clk) begin
    $display("%0t: WrEn=%b WrData=%h RdEn=%b | RdData=%h Count=%0d Full=%b Empty=%b AF=%b AE=%b Ov=%b Un=%b",
             $time, WrEn, WrData, RdEn, RdData, Count, Full, Empty, AlmostFull, AlmostEmpty, Overflow, Underflow);
end

initial begin: main_logic
    $timeformat(-9, 0, " ns", 0);  // print %t in ns
    // inputs change 1 ns before the rising edge (4, 14, 24, ...)
    Rst_n  = 1;
    WrEn   = 0;
    RdEn   = 0;
    WrData = '0;
    #(CLK_PERIOD/2-1); // 4

    // async reset: outputs go to reset values right away (Empty=1, AE=1, others 0)
    Rst_n = 0;
    #(2*CLK_PERIOD);
    Rst_n = 1;
    #(CLK_PERIOD);

    // write one value, read it back (RdData shows it one cycle after the write)
    WrEn   = 1;
    WrData = 8'hA5;
    #(CLK_PERIOD);
    WrEn   = 0;
    RdEn   = 1;
    #(CLK_PERIOD);
    RdEn   = 0;

    // read from empty -> Underflow pulse for one cycle
    RdEn = 1;
    #(CLK_PERIOD);
    RdEn = 0;
    #(CLK_PERIOD);

    // fill to full: 8'h10, 8'h11, ... (watch AE, AF and Full change)
    WrEn = 1;
    for (int i = 0; i < DEPTH; i++) begin
        WrData = 8'h10 + i;
        #(CLK_PERIOD);
    end

    // write to full -> ignored, Overflow pulse for one cycle
    WrData = 8'hEE;
    #(CLK_PERIOD);
    WrEn = 0;
    #(CLK_PERIOD);

    // read + write together when full -> allowed, Count stays DEPTH
    WrEn   = 1;
    WrData = 8'hCC;
    RdEn   = 1;
    #(CLK_PERIOD);
    WrEn   = 0;
    RdEn   = 0;
    #(CLK_PERIOD);

    // drain to empty: 8'h11 ... 8'h1F, 8'hCC (in write order)
    RdEn = 1;
    #(DEPTH*CLK_PERIOD);
    RdEn = 0;
    #(CLK_PERIOD);

    // read + write together when empty -> only the write happens, Underflow pulse
    WrEn   = 1;
    WrData = 8'h77;
    RdEn   = 1;
    #(CLK_PERIOD);
    WrEn   = 0;
    RdEn   = 0;
    #(CLK_PERIOD);

    // write a few more, then reset in the middle -> back to reset values
    WrEn = 1;
    for (int i = 0; i < 4; i++) begin
        WrData = 8'h30 + i;
        #(CLK_PERIOD);
    end
    WrEn = 0;
    #(CLK_PERIOD/2);   // reset between clock edges (async)
    Rst_n = 0;
    #(2*CLK_PERIOD);
    Rst_n = 1;
    #(CLK_PERIOD/2);
    #(2*CLK_PERIOD);

    $display("simulation finished");
    $finish();
end

parameter V_TIMEOUT = (200*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
