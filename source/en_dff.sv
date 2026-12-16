// DFF with EN.

module en_dff
(
    input  logic       clk,
    input  logic [3:0] DataQ100H,
    input  logic       EnQ100H,
    output logic [3:0] DataQ101H 

);

always_ff @(posedge clk) begin
    if(EnQ100H) begin
        DataQ101H <= DataQ100H;
    end
end

endmodule

