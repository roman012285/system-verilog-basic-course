`include "macros.vh"

// FIFO storage: one write port (registered), one read port (combinational).
// No reset: the memory contents are don't-care until written (the FIFO's
// pointers/count are reset, so nothing is read before it is written).

module fifo_mem
import gen_package::*;
(
    input logic                Clk,
    input logic                WrEn,
    input t_fifo_data_width    DataIn,
    input t_fifo_addr_width    WrAddr,
    input t_fifo_addr_width    RdAddr,
    output t_fifo_data_width   DataOut
);

    logic [WIDTH-1:0] mem [DEPTH-1:0];   //t_fifo_data_width mem [DEPTH-1:0];
 
    `DFF_EN(mem[WrAddr], DataIn, Clk, WrEn)

    assign DataOut = mem[RdAddr];

endmodule
