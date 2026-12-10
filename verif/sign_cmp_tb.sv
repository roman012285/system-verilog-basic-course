module sign_cmp_tb();

parameter WIDTH = 4;

logic [WIDTH-1:0] data_a;
logic [WIDTH-1:0] data_b;
logic             sign;
logic             a_greater;
logic             equal;
logic             a_smaller;

sign_cmp sign_cmp
(
    .data_a(data_a),
    .data_b(data_b),
    .sign(sign),
    .a_greater(a_greater),
    .equal(equal),
    .a_smaller(a_smaller)
);

initial begin
    sign = 0;
    data_a = ($bits(data_a))'(3); // WIDTH'(3)
    data_b = 4'h1;
    #10

    data_a = 4'h1;
    data_b = 4'h3;
    #10

    data_a = 4'h3;
    data_b = 4'h3;
    #10

    sign = 1;
    data_a = 4'hb;
    data_b = 4'h4;
    #10

    data_a = 4'h4;
    data_b = 4'hb;
    #10

    data_a = 4'h3;
    data_b = 4'h3;
    #10
    
    $display("finished successfully");
    $finish();

end

parameter V_TIMEOUT = 1000;
initial begin: timeout_block
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end
endmodule