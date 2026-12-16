// DFF with sync RST. high active

module sync_rst_dff
(
    input  logic       clk,
    input  logic [3:0] DataQ100H,
    input  logic       Rst,
    output logic [3:0] DataQ101H 

);

always_ff @(posedge clk) begin
    if(Rst) begin
        DataQ101H <= '0;
    end
    else begin
        DataQ101H <= DataQ100H;
    end
end

endmodule

