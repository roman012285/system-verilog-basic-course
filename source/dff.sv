// basic D-FF

module dff
(
    input  logic clk,
    input  logic DataQ100H,
    output logic DataQ101H 

);

always_ff @(posedge clk) begin  
    DataQ101H <= DataQ100H;
end

endmodule