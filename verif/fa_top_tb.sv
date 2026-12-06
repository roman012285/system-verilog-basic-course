module fa_top_tb();

logic [3:0] tb_data_ina;
logic [3:0] tb_data_inb;
logic       tb_carry_in;
logic [3:0] tb_sum_out;
logic       tb_carry_out;
logic       zero_flag;

parameter DELAY = 10;
fa_top fa_top_dut
(
    .data_ina (tb_data_ina),
    .data_inb (tb_data_inb),
    .carry_in (tb_carry_in),
    .sum_out  (tb_sum_out),
    .carry_out(tb_carry_out),
    .zero_flag(zero_flag)
    .ovf_flag () // not connected
);

initial begin: main_tb
   tb_data_ina = '0;
   tb_data_inb = '0;
   tb_carry_in = '0;
   #DELAY;

   tb_data_ina = 4'h5;
   tb_data_inb = '0;
   tb_carry_in = '0;
   #DELAY;

   tb_data_ina = 4'h5;
   tb_data_inb = 4'h6;   // 4'b0110, 4'd6
   tb_carry_in = '0;
   #DELAY;

   tb_data_ina = 4'ha;
   tb_data_inb = 4'hb;   // 4'd11
   tb_carry_in = '0;
   #DELAY; 

   tb_data_ina = 4'ha;
   tb_data_inb = 4'hb;   // 4'd11
   tb_carry_in = 1'b1;
   #DELAY; 

   tb_data_ina = 4'hf;
   tb_data_inb = 4'hf;   // 4'd15
   tb_carry_in = 1'b1;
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