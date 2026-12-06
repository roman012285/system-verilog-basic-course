// 1bit F.A test bench

module full_adder_1bit_tb ();

logic a;
logic b;
logic cin;
logic s;
logic cout;

full_adder_1bit full_adder_1bit
(
    .a   (a),
    .b   (b),
    .cin (cin),
    .s   (s),
    .cout(cout)
);

// all 8 possible inputs (truth table)
//  a b cin | cout s
//  0 0  0  |  0   0
//  0 0  1  |  0   1
//  0 1  0  |  0   1
//  0 1  1  |  1   0
//  1 0  0  |  0   1
//  1 0  1  |  1   0
//  1 1  0  |  1   0
//  1 1  1  |  1   1
parameter DELAY = 10;
initial begin
    a   = '0;
    b   = '0;
    cin = '0;
    #DELAY;         // 0+0+0 = 0 -> cout=0 s=0
    if(cout != 0 || s !=0) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end
    
    a   = 1'b1;
    b   = '0;
    cin = '0;
    #DELAY;         // 1+0+0 = 1 -> cout=0 s=1
    if(cout != 0 || s !=1) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

    a   = '0;
    b   = 1'b1;
    cin = '0;
    #DELAY;         // 0+1+0 = 1 -> cout=0 s=1
    if(cout != 0 || s !=1) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

    a   = 1'b1;
    b   = 1'b1;
    cin = '0;
    #DELAY;         // 1+1+0 = 2 -> cout=1 s=0
    if(cout != 1 || s !=0) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

    a   = '0;
    b   = '0;
    cin = 1'b1;
    #DELAY;         // 0+0+1 = 1 -> cout=0 s=1
    if(cout != 0 || s !=1) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

    a   = 1'b1;
    b   = '0;
    cin = 1'b1;
    #DELAY;         // 1+0+1 = 2 -> cout=1 s=0
    if(cout != 1 || s !=0) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

    a   = '0;
    b   = 1'b1;
    cin = 1'b1;
    #DELAY;         // 0+1+1 = 2 -> cout=1 s=0
    if(cout != 1 || s !=0) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

    a   = 1'b1;
    b   = 1'b1;
    cin = 1'b1;
    #DELAY;         // 1+1+1 = 3 -> cout=1 s=1
    if(cout != 1 || s !=1) begin
        $display("The value of a=%b, the value of b=%b and the value of cin=%b but cout and s values are wrong",a,b,cin);
    end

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
