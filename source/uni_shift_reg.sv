/********************************************************
// universal shift reg
//
// 4 bits universal shift register with a 3 bits operation select (S).
// Priority: Rst > Load > S
//
//   Rst  = 1  -> reset, output = 0
//   Load = 1  -> load the register with the input value
//
//   S (Rst = 0, Load = 0):
//   S = 0 -> logical shift left      (a 0 enters from the right)
//            0110 -> 1100 -> 1000
//   S = 1 -> logical shift right     (a 0 enters from the left)
//            1011 -> 0101 -> 0010
//   S = 2 -> arithmetic shift right  (the MSB / sign bit is kept)
//            1101 -> 1110
//   S = 3 -> rotate left             (the MSB goes around to the LSB)
//            1011 -> 0111 -> 1110
//   S = 4 -> rotate right            (the LSB goes around to the MSB)
//            1011 -> 1101
//   S = 5, 6, 7 -> hold, the register keeps its value
//*********************************************************/

`include "macros.vh"

module uni_shift_reg
(
    input  logic       Clock,
    input  logic       RstQ100H,          // sync reset, high active
    input  logic       LoadQ100H,         // load LoadDataInQ100H
    input  logic [2:0] SelQ100H,          // operation select (S)
    input  logic [3:0] LoadDataInQ100H,   // value to load
    output logic [3:0] DataOutQ101H       // register output
);

logic [3:0] DataInQ100H;

`DFF(DataOutQ101H, DataInQ100H, Clock)

always_comb begin
    if(RstQ100H) begin
        DataInQ100H = '0;
    end
    else if(LoadQ100H) begin
        DataInQ100H = LoadDataInQ100H;
    end
    else begin
        unique case(SelQ100H)
            3'b000: DataInQ100H = DataOutQ101H << 1;  
            3'b001: DataInQ100H = DataOutQ101H >> 1;
            3'b010: DataInQ100H = $signed(DataOutQ101H) >>> 1;
            3'b011: DataInQ100H = {DataOutQ101H[2:0], DataOutQ101H[3]};
            3'b100: DataInQ100H = {DataOutQ101H[0], DataOutQ101H[3:1]}; 
            default: DataInQ100H = DataOutQ101H;    
        endcase
    end
end

endmodule


