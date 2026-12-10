module basic_op_tb();


logic [3:0]  data_a;
logic [3:0]  data_b;
logic        swap;
logic        arith;
logic [3:0] out_a;
logic [3:0] out_b;
logic       carry; 

basic_op basic_op
(
   .data_a(data_a),
   .data_b(data_b),
   .swap(swap),
   .arith(arith),
   .out_a(out_a),
   .out_b(out_b),
   .carry(carry) 
);

initial begin: main_tb_logic
    data_a = '0;
    data_b = '0;
    swap   = '0;
    arith  = '0;
    #10

    data_a = 4'h5;
    data_b = 4'hf;
    swap   = '0;
    arith  = '0;
    #10

    data_a = 4'h5;
    data_b = 4'hf;
    swap   = 1'b1;
    arith  = 1'b1;
    #10

    $display("finished successfully");
    $finish();

end

parameter V_TIMEOUT = 200;

initial begin
    #V_TIMEOUT
    $display("time out error");
    $finish();
end



endmodule