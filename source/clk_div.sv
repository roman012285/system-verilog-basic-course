// clock devider by factor of 2

`include "macros.vh"

module clk_div
(
    input logic  Clk,
    input logic  Rst,
    output logic ClkOut
);


`DFF_ARST(ClkOut, ~ClkOut, Clk, Rst) 


endmodule

