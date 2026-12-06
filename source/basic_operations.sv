// In that file we are going to demonstrate some basic verilog assignments

module basic_operations
(
    input  logic [3:0]  in_a,    // 4 bit width
    input  logic [5:0]  in_b,
    output logic [3:0]  out_a,
    output logic [3:0]  out_b,
    output logic [31:0] out_c,
    output logic [3:0]  out_d,
    output logic        carry
);

assign out_a = in_a;  
assign out_b[3] = in_a[2];

assign out_c[3:0]   = 4'h5;   // out_c[3:0] = 0101
assign out_c[8:4]   = 5'h5;   // out_c[8:4] = 00101
assign out_c[13:9]  = 5'd17;
assign out_c[17:14] = 4'b0000;
assign out_c[22:18] = 5'b11111;  // '1   

logic [3:0] a, b, e;
logic [7:0] c;
logic [11:0] d;

assign a = 4'b0101; 
assign b = 4'ha; // 1010
assign c = {a,b}; //01011010
assign d = {3{a}}; // 010101010101
assign e = {2{2'b01}}; //0101

//adder + 
assign {carry, out_d} = in_a + in_b; // 1000 + 1000 = 10000

logic g_or1, g_or2, out_or, out_and, out_xor; // 1bit width
logic [3:0]  x3, x_not, two_complement;

assign out_or  = g_or1 | g_or2; // or
assign out_and = g_or1 & g_or2; // and
assign out_xor = g_or1 ^ g_or2; // xor
assign x3      = out_c[3:0] & out_c[7:4]; // 
assign x_not   = ~out_c[3:0]; //0101 -> 1010;

assign two_complement = ~out_c[3:0] + 4'h1;


endmodule 