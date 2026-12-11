// 8-bit ALU (combinational)
// INPUT:  two 8-bit operands (data_a, data_b) and a 3-bit op_code
// OUTPUT: 8-bit result, carry_flag (carry out of the ADD), zero_flag (result == 0)
//
//  op_code | operation
//  --------+-----------------------------------------------
//    000   | ADD    : result = a + b   (sets carry_flag)
//    001   | SUB    : result = a - b
//    010   | PASS A : result = a
//    011   | PASS B : result = b
//    100   | INC    : result = a + 1
//    101   | NEG    : result = -a      (two's complement)
//    110   | SRA    : result = a >>> b (arithmetic shift right, keeps sign)
//    111   | SLL    : result = a << b  (logical shift left)

module alu
(
    input  logic [7:0] data_a,
    input  logic [7:0] data_b,
    input  logic [2:0] op_code,
    output logic [7:0] result,
    output logic       carry_flag,
    output logic       zero_flag
);


// logics helps avoid 8x1 mux in carry_out
logic [8:0] add_res;                            // 9 bits: [8] is the carry out

assign add_res    = data_a + data_b;            // adder lives outside the case
assign carry_flag = (op_code == 3'b000) & add_res[8];  // comparator + AND, no mux

assign zero_flag = (!result) ? 1'b1 : 1'b0;

always_comb begin
    case(op_code)
        3'b000:  result              = add_res[7:0];
        3'b001:  result              = data_a - data_b; 
        3'b010:  result              = data_a;
        3'b011:  result              = data_b;
        3'b100:  result              = data_a + 1;
        3'b101:  result              = ~data_a + 1; 
        3'b110:  result              = $signed(data_a) >>> data_b;
        3'b111:  result              = data_a << data_b;
        default: result              = '0;                   
    endcase
end

endmodule