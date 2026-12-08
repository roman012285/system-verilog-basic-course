//demonstration of Trinary assignment

module mux1
(
    input  logic[1:0] in_a,
    input  logic[1:0] in_b,
    input  logic[1:0] in_c,
    input  logic      sel1,
    input  logic      sel2,
    output logic[1:0] out_a,
    output logic[1:0] out_b
);

assign out_a = (sel1 == 1'b1) ? in_a : in_b;  
assign out_b = (sel1) ? in_a : (sel2) ? in_b : in_c;

endmodule