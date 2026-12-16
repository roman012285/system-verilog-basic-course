// 4 bits Universal counter
// RST = 1 -> output = 0
// Load = 1 -> Loadin the counter with initial value
// up = 1  -> count up
// up = 0 -> count down

`include "macros.vh"

module uni_counter 
(
    input logic        Clock,
    input logic        RstQ100H,
    input logic        UpQ100H,
    input logic        LoadQ100H,
    input logic [3:0]  LoadDataInQ100H,
    output logic [3:0] DataOutQ101H

);

logic [3:0] DataInQ100H;

`DFF(DataOutQ101H, DataInQ100H, Clock) 

always_comb begin: counter_logic
    if(RstQ100H) begin
        DataInQ100H = '0;
    end
    else if(LoadQ100H) begin
       DataInQ100H =  LoadDataInQ100H;
    end
    else if(UpQ100H) begin
        DataInQ100H =  DataOutQ101H + 1;
    end
    else begin
        DataInQ100H =  DataOutQ101H - 1;
    end
end

endmodule