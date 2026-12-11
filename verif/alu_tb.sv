module alu_tb();

parameter DELAY = 10;

logic [7:0] tb_data_a;
logic [7:0] tb_data_b;
logic [2:0] tb_op_code;
logic [7:0] tb_result;
logic       tb_carry_flag;
logic       tb_zero_flag;

alu alu_dut
(
    .data_a    (tb_data_a),
    .data_b    (tb_data_b),
    .op_code   (tb_op_code),
    .result    (tb_result),
    .carry_flag(tb_carry_flag),
    .zero_flag (tb_zero_flag)
);

initial begin: main_tb
    // ADD (000)
    tb_op_code = 3'b000;
    tb_data_a  = 8'h05;
    tb_data_b  = 8'h03;     // result = 08, carry = 0, zero = 0
    #DELAY;

    tb_data_a  = 8'hFF;
    tb_data_b  = 8'h01;     // result = 00, carry = 1, zero = 1
    #DELAY;

    // SUB (001)
    tb_op_code = 3'b001;
    tb_data_a  = 8'h0A;
    tb_data_b  = 8'h03;     // result = 07
    #DELAY;

    tb_data_a  = 8'h03;
    tb_data_b  = 8'h03;     // result = 00, zero = 1
    #DELAY;

    // PASS A (010)
    tb_op_code = 3'b010;
    tb_data_a  = 8'h3C;
    tb_data_b  = 8'hC3;     // result = 3C
    #DELAY;

    // PASS B (011)
    tb_op_code = 3'b011;    // result = C3
    #DELAY;

    // INC (100)
    tb_op_code = 3'b100;
    tb_data_a  = 8'h7F;     // result = 80
    #DELAY;

    tb_data_a  = 8'hFF;     // result = 00, zero = 1, carry = 0 (carry only on ADD)
    #DELAY;

    // NEG (101)
    tb_op_code = 3'b101;
    tb_data_a  = 8'h05;     // result = FB (-5)
    #DELAY;

    tb_data_a  = 8'h00;     // result = 00, zero = 1
    #DELAY;

    // SRA (110) - arithmetic shift right, sign bit is copied
    tb_op_code = 3'b110;
    tb_data_a  = 8'h80;
    tb_data_b  = 8'h02;     // result = E0 (1000_0000 -> 1110_0000)
    #DELAY;

    tb_data_a  = 8'h40;     // result = 10 (0100_0000 -> 0001_0000)
    #DELAY;

    // SLL (111) - logical shift left
    tb_op_code = 3'b111;
    tb_data_a  = 8'h03;
    tb_data_b  = 8'h02;     // result = 0C
    #DELAY;

    tb_data_a  = 8'h81;
    tb_data_b  = 8'h01;     // result = 02 (MSB falls out)
    #DELAY;

    $finish();
end

parameter V_TIMEOUT = 1000;
initial begin: timeout_block
    #V_TIMEOUT
    $finish();
end

endmodule
