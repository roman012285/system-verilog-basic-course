// detect '11' in a series - moore state machine

`include "macros.vh"

module series_detector_mo
import gen_package::*;
(
    input logic  Clock,
    input logic  Rst,
    input logic  DataIn,
    output logic DetectValid

);

t_states State, next_State;

// State register
`DFF_SRST_VAL(State, next_State, Clock, Rst, IDLE)

always_comb begin
    case(State)
        IDLE: begin
            if(DataIn) next_State = FO;
            else       next_State = IDLE;
        end
        FO: begin
            if(DataIn) next_State = SO;
            else       next_State = IDLE;
        end
        SO: begin
            if(DataIn) next_State = SO;
            else       next_State = IDLE;
        end
        default: next_State = IDLE;
    endcase
end

assign DetectValid = (State == SO) ? 1'b1 : 1'b0;

endmodule