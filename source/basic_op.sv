//**********************************************************
// INPUTS:  data_a, data_b width 4
// INPUTS:  swap and arith 1 bit flags
// OUTPUTS: out_a and out_b 4 bit width
// OUTPUTS: carry 1 bit width
// Author:  Roman Gilgor
// Date  :  xx/xx/2026
//**********************************************************
// description:
// if swap = 0 -> out_a = a, swap = 1 -> out_a = b
// if arith =0 -> out_b = a+b, arith = 1 -> out_b = -a
//**********************************************************

module basic_op
(
   input logic [3:0]  data_a,
   input logic [3:0]  data_b,
   input logic        swap,
   input logic        arith,
   output logic [3:0] out_a,
   output logic [3:0] out_b,
   output logic       carry 
);

always_comb begin
    if(swap) begin
        out_a = data_b;
    end
    else begin
        out_a = data_a;
    end

    if(arith) begin
        out_b = ~data_a + 4'h1;
        carry = '0;
    end
    else begin 
        {carry, out_b} = data_a + data_b;
    end
end


endmodule