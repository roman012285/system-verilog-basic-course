module biggest_byte_tb();

parameter WIDTH = 32;           // 4 bytes: [31:24] [23:16] [15:8] [7:0]
parameter DELAY = 10;

logic [WIDTH-1:0] tb_data_in;
logic [7:0]       tb_biggest;
logic [$clog2(WIDTH/8)-1:0] tb_index;   // 4 bytes -> 2 bits
logic             tb_valid;

biggest_byte #(.WIDTH(WIDTH)) biggest_byte_dut
(
    .data_in(tb_data_in),
    .biggest(tb_biggest),
    .index  (tb_index),
    .valid  (tb_valid)
);

initial begin: main_tb
    // all zeros                                    -> valid = 0 (no positive byte)
    tb_data_in = 32'h00_00_00_00;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

    // one positive byte                            -> biggest = 0x45, index = 2, valid = 1
    tb_data_in = 32'h00_45_00_00;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

    // biggest in the first byte                    -> biggest = 0x7f, index = 0, valid = 1
    tb_data_in = 32'h11_11_11_7F;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

    // biggest in the last byte                     -> biggest = 0x7f, index = 3, valid = 1
    tb_data_in = 32'h7F_11_11_11;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

    // tie - two equal biggest bytes                -> biggest = 0x30, index = 1, valid = 1 (first one wins)
    tb_data_in = 32'h30_00_30_00;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

    // signed check: 0xFF is -1, not 255            -> biggest = 0x01, index = 2, valid = 1
    tb_data_in = 32'h00_01_00_FF;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

    // all bytes negative                           -> valid = 0 (no positive byte)
    tb_data_in = 32'hF0_FE_F0_F0;
    #DELAY;
    $display("data_in = %h -> biggest = %h (%0d), index = %0d, valid = %b", tb_data_in, tb_biggest, $signed(tb_biggest), tb_index, tb_valid);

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
