/***************************************************
// IMPLEMENTATION OF FULL ADDER using 4 1 bit adders
// Inputs : data_ina, data_inb 4 bit width
// Inputs : Carry_in 1 bit width
// Output : sum_out 4 bit width
// Carry_out : 1bit width
// Designer : Roman Gilgor
// 12.6.26
********************************************************/

module fa_top
(
    input logic [3:0]  data_ina, 
    input logic [3:0]  data_inb, 
    input logic        carry_in,
    output logic [3:0] sum_out,
    output logic       carry_out, 
    output logic       zero_flag,
    output logic       ovf_flag
);

logic c01, c12, c23;

full_adder_1bit fa0
(
    .a(data_ina[0]),
    .b(data_inb[0]),
    .cin(carry_in),
    .s(sum_out[0]),
    .cout(c01)
);

full_adder_1bit fa1
(
    .a(data_ina[1]),
    .b(data_inb[1]),
    .cin(c01),
    .s(sum_out[1]),
    .cout(c12)
);

full_adder_1bit fa2
(
    .a(data_ina[2]),
    .b(data_inb[2]),
    .cin(c12),
    .s(sum_out[2]),
    .cout(c23)
);

full_adder_1bit fa3
(
    .a(data_ina[3]),
    .b(data_inb[3]),
    .cin(c23),
    .s(sum_out[3]),
    .cout(carry_out)
);


assign zero_flag = ~(|sum_out);
assign ovf_flag  = &{carry_out, sum_out};




endmodule