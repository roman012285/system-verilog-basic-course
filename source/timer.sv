// General timer that count until CYC_NUM_CNT

module timer #(parameter CYC_NUM_CNT = 1000000) 
(
    input logic  Clock,
    input logic  Rst,
    output logic Tick
);
    
logic [$clog2(CYC_NUM_CNT)-1:0] Counter, Counter_next;

`DFF_SRST(Counter, Counter_next, Clock, Rst) 

always_comb begin
    if(Counter == (CYC_NUM_CNT-1)) Counter_next = '0;  
    else                           Counter_next = Counter + 1;
end

assign Tick = (Counter == (CYC_NUM_CNT-1)) ? 1'b1: 1'b0;

endmodule