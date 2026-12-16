// 4 bit shift right register


module srr_4bits
(
    input  logic DataInQ100H,
    input  logic Rst,
    input  logic Clock,
    output logic DataOutQ100H,
    output logic DataOutQ101H,
    output logic DataOutQ102H,
    output logic DataOutQ103H,
    output logic DataOutQ104H

);

assign DataOutQ100H = DataInQ100H;

always_ff @(posedge Clock) begin
    if(Rst) begin
        DataOutQ101H <= '0;
        DataOutQ102H <= '0;
        DataOutQ103H <= '0;
        DataOutQ104H <= '0;
    end
    else begin
       DataOutQ101H <= DataInQ100H;
       DataOutQ102H <= DataOutQ101H; 
       DataOutQ103H <= DataOutQ102H;
       DataOutQ104H <= DataOutQ103H;
    end
end

endmodule