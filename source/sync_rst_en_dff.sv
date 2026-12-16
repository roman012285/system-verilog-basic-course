// DFF with sync RST (high active) and EN. RST has priority over EN

module sync_rst_en_dff
(
    input  logic       clk,
    input  logic       Rst,
    input  logic [3:0] DataQ100H,
    input  logic       EnQ100H,
    output logic [3:0] DataQ101H

);

always_ff @(posedge clk) begin
    if(Rst) begin
        DataQ101H <= '0;
    end
    else if(EnQ100H) begin
        DataQ101H <= DataQ100H;
    end
end

endmodule
