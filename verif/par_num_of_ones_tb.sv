module par_num_of_ones_tb();

parameter DELAY = 10;

logic [31:0] tb_vec_in;
logic [5:0]  tb_cnt_out;      // count can reach 32 -> needs 6 bits

par_num_of_ones par_num_of_ones_dut
(
    .vec_in (tb_vec_in),
    .cnt_out(tb_cnt_out)
);

initial begin: main_tb
    tb_vec_in = '0;                 // no ones                  -> 0
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = '1;                 // all ones                 -> 32
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    // one byte at a time - checks each tree separately
    tb_vec_in = 32'h0000_00FF;      // tree0 full               -> 8
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 32'h0000_FF00;      // tree1 full               -> 8
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 32'h00FF_0000;      // tree2 full               -> 8
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 32'hFF00_0000;      // tree3 full               -> 8
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    // byte boundaries - LSB and MSB of neighbouring trees
    tb_vec_in = 32'h0000_0180;      // bit 7 + bit 8            -> 2
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 32'h8000_0001;      // only MSB + only LSB      -> 2
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    // different count in every tree: 1 + 2 + 3 + 4
    tb_vec_in = 32'h0F07_0301;      // 4 + 3 + 2 + 1            -> 10
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

    tb_vec_in = 32'h5555_5555;      // 0101...0101              -> 16
    #DELAY;
    $display("vec_in = %h, cnt_out = %0d", tb_vec_in, tb_cnt_out);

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
