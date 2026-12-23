`include "macros.vh"

// Synchronous FIFO - see docs/FIFO_HAS_ver1.pdf

module fifo
import gen_package::*;
(
    input  logic                   Clk,
    input  logic                   Rst_n,

    // write side
    input  logic                   WrEn,
    input  t_fifo_data_width       WrData,

    // read side
    input  logic                   RdEn,
    output t_fifo_data_width       RdData,

    // status registers
    output logic                   Full,
    output logic                   Empty,
    output logic                   AlmostFull,   // Count >= AF_LEVEL
    output logic                   AlmostEmpty,  // Count <= AE_LEVEL
    output logic [$clog2(DEPTH):0] Count,        // occupancy

    // error status
    output logic                   Overflow,     // write when full
    output logic                   Underflow     // read when empty
);

logic [$clog2(DEPTH):0] next_Count;
logic                   WrEnValid;
logic                   RdEnValid;
logic                   next_Full, next_Empty;
logic                   next_AlmostFull, next_AlmostEmpty;
logic                   next_Overflow, next_Underflow;
t_fifo_addr_width       RdPtr, next_RdPtr;
t_fifo_addr_width       WrPtr, next_WrPtr;

// HAS 2: generate-if checked once at elaboration; $fatal stops it if the levels are illegal
// simulation only (build.tcl defines SIM for xvlog); synthesis skips this block
`ifdef SIM_ONLY
if (!(0 < AE_LEVEL && AE_LEVEL < AF_LEVEL && AF_LEVEL < DEPTH)) begin : g_level_check
    $fatal(1, "fifo: need 0 < AE_LEVEL < AF_LEVEL < DEPTH (AE=%0d AF=%0d DEPTH=%0d)",
           AE_LEVEL, AF_LEVEL, DEPTH);
end
`endif

// counter logic
always_comb begin:CountLogic
    next_Count = Count; // no read and no write
    case({WrEnValid, RdEnValid})
        2'b10: next_Count = Count + 1;
        2'b01: next_Count = Count - 1;
        default: next_Count = Count;
    endcase

end

// Write Pointer logic
always_comb begin
    next_WrPtr = WrPtr;
    if(WrEnValid) next_WrPtr = (WrPtr == (DEPTH-1)) ? '0 : WrPtr + 1;
end

// Read Pointer logic
always_comb begin
    next_RdPtr = RdPtr;
    if(RdEnValid) next_RdPtr = (RdPtr == (DEPTH-1)) ? '0 : RdPtr + 1;
end

// fifo memory instantiation
fifo_mem mem
(
    .Clk(Clk),
    .WrEn(WrEnValid),
    .DataIn(WrData),
    .WrAddr(WrPtr),
    .RdAddr(RdPtr),
    .DataOut(RdData)
);

assign RdEnValid = RdEn & (~Empty);
assign WrEnValid = WrEn & (~Full || RdEn);  // RdEn allows a simultaneous read and write when fifo is full

// output next logic computed from Counter
assign next_Full         = (next_Count == DEPTH);
assign next_Empty        = (next_Count == '0);
assign next_AlmostFull   = (next_Count >= AF_LEVEL);
assign next_AlmostEmpty  = (next_Count <= AE_LEVEL);
assign next_Overflow     = (WrEn && (~WrEnValid));
assign next_Underflow    = (RdEn && (~RdEnValid));

// flops
`DFF_ARST_N_VAL(Count, next_Count, Clk, Rst_n, '0)
`DFF_ARST_N_VAL(Full, next_Full, Clk, Rst_n, 1'b0)
`DFF_ARST_N_VAL(Empty, next_Empty, Clk, Rst_n, 1'b1)
`DFF_ARST_N_VAL(AlmostFull, next_AlmostFull, Clk, Rst_n, 1'b0)
`DFF_ARST_N_VAL(AlmostEmpty, next_AlmostEmpty, Clk, Rst_n, 1'b1)
`DFF_ARST_N_VAL(Overflow, next_Overflow, Clk, Rst_n, 1'b0)
`DFF_ARST_N_VAL(Underflow, next_Underflow, Clk, Rst_n, 1'b0)
`DFF_ARST_N_VAL(WrPtr, next_WrPtr, Clk, Rst_n, '0)
`DFF_ARST_N_VAL(RdPtr, next_RdPtr, Clk, Rst_n, '0)

endmodule