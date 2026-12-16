// DFF with Async RST. high active

module async_rst_dff
(
    input  logic       clk,
    input  logic [3:0] DataQ100H,
    input  logic       Rst,
    output logic [3:0] DataQ101H 

);

always_ff @(posedge clk or posedge Rst) begin
    if(Rst) begin
        DataQ101H <= '0;
    end
    else begin
        DataQ101H <= DataQ100H;
    end
end

endmodule


/*
// negede RST Async flop
always_ff @(posedge clk or negedge Rst) begin
    if(!Rst) begin
        DataQ101H <= '0;
    end
    else begin
        DataQ101H <= DataQ100H;
    end
end

endmodule

*/