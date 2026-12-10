module num_of_ones_tb();

parameter WIDTH = 6;
parameter DELAY = 10;

logic [WIDTH-1:0]       tb_vec_in;      // [5:0]
logic [$clog2(WIDTH):0] tb_cnt_out;     // [3:0] - $clog2(6) = 3, count can reach 6

num_of_ones #(.WIDTH(WIDTH)) num_of_ones_dut
(
    .vec_in (tb_vec_in),
    .cnt_out(tb_cnt_out)
);

initial begin: main_tb
    tb_vec_in = '0;                 // no ones          -> 0
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = '1;                 // all ones         -> 6
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 6'b000001;          // only LSB         -> 1
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 6'b100000;          // only MSB         -> 1
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 6'b010101;          // alternating      -> 3
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 6'b000111;          // 3 ones grouped   -> 3
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 6'b110110;          // 4 ones           -> 4
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 6'b011111;          // 5 ones           -> 5
    #DELAY;
    $display("vec_in = %b, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    $display("simulation finished successfully");
    $finish();
end

parameter V_TIMEOUT = 1000;
initial begin: timeout_block
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
