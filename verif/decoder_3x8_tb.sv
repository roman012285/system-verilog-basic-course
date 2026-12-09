module decoder_3x8_tb();

logic [2:0] tb_data_in;
logic [7:0] tb_data_out;

parameter DELAY = 10;
decoder_3x8 decoder_3x8_dut
(
    .data_in  (tb_data_in),
    .data_out (tb_data_out)
);

initial begin: main_tb
   tb_data_in = 3'b000;
   #DELAY;

   tb_data_in = 3'b001;
   #DELAY;

   tb_data_in = 3'b010;
   #DELAY;

   tb_data_in = 3'b011;
   #DELAY;

   tb_data_in = 3'b100;
   #DELAY;

   tb_data_in = 3'b101;
   #DELAY;

   tb_data_in = 3'b110;
   #DELAY;

   tb_data_in = 3'b111;
   #DELAY;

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
