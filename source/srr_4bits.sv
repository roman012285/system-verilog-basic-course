// 4 bit shift right register

`include "macros.vh"

module srr_4bits
(
    input  logic DataInQ100H,
    input  logic Rst,
    input  logic Clock,
    output logic DataOutQ100H,
    output logic DataOutQ101H,
    output logic DataOutQ102H,
    output logic DataOutQ103H,
    output logic DataOutQ104H

);

assign DataOutQ100H = DataInQ100H;

`DFF_SRST(DataOutQ101H, DataInQ100H, Clock, Rst)
`DFF_SRST(DataOutQ102H, DataOutQ101H, Clock, Rst)
`DFF_SRST(DataOutQ103H, DataOutQ102H, Clock, Rst)
`DFF_SRST(DataOutQ104H, DataOutQ103H, Clock, Rst)


endmodule