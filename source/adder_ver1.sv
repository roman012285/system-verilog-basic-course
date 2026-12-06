/**************************
// IMPLEMENTATION OF FULL ADDER
// Inputs : data_ina, data_inb 4 bit width
// Inputs : Carry_in 1 bit width
// Output : sum_out 4 bit width
// Carry_out : 1bit width
// Designer : Roman Gilgor
// 12.6.26
**************************/


module adder_ver1
(
    input logic [3:0]  data_ina, 
    input logic [3:0]  data_inb, 
    input logic        carry_in,
    output logic [3:0] sum_out,
    output logic       carry_out
);

   assign {carry_out, sum_out} = data_ina + data_inb + carry_in;

endmodule