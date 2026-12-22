// ---------------------------------------------------------------------------
// macros.vh - D flip-flop macros
//
// Usage:  `include "macros.vh"
//         `DFF_SRST_EN(DataQ101H, DataQ100H, clk, Rst, EnQ100H)
//
// Argument order is always: Q, D, Clk [, Rst] [, En]
//   - Q and D can be any width (Q must be declared as logic in the module)
//   - Rst is active high and resets Q to all zeros
//   - Rst has priority over En
// ---------------------------------------------------------------------------

`ifndef MACROS_VH
`define MACROS_VH

// 1. Plain DFF
`define DFF(Q, D, Clk)                      \
always_ff @(posedge Clk) begin              \
    Q <= D;                                 \
end

// 2. DFF with async reset (active high)
`define DFF_ARST(Q, D, Clk, Rst)            \
always_ff @(posedge Clk or posedge Rst) begin \
    if (Rst) Q <= '0;                       \
    else     Q <= D;                        \
end

// 3. DFF with sync reset (active high)
`define DFF_SRST(Q, D, Clk, Rst)            \
always_ff @(posedge Clk) begin              \
    if (Rst) Q <= '0;                       \
    else     Q <= D;                        \
end

// 4. DFF with async reset (active high) and enable
`define DFF_ARST_EN(Q, D, Clk, Rst, En)     \
always_ff @(posedge Clk or posedge Rst) begin \
    if (Rst)     Q <= '0;                   \
    else if (En) Q <= D;                    \
end

// 5. DFF with sync reset (active high) and enable
`define DFF_SRST_EN(Q, D, Clk, Rst, En)     \
always_ff @(posedge Clk) begin              \
    if (Rst)     Q <= '0;                   \
    else if (En) Q <= D;                    \
end

// 6. DFF with enable, no reset
`define DFF_EN(Q, D, Clk, En)               \
always_ff @(posedge Clk) begin              \
    if (En) Q <= D;                         \
end

// 7. DFF with sync reset (active high) and reset value
`define DFF_SRST_VAL(Q, D, Clk, Rst, RstVal) \
always_ff @(posedge Clk) begin              \
    if (Rst) Q <= RstVal;                   \
    else     Q <= D;                        \
end

// 8. DFF with async reset (active low) and reset value
`define DFF_ARST_N_VAL(Q, D, Clk, RstN, RstVal) \
always_ff @(posedge Clk or negedge RstN) begin  \
    if (!RstN) Q <= RstVal;                     \
    else       Q <= D;                          \
end

`endif // MACROS_VH
