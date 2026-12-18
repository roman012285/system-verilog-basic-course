// detect '11' in a series - meally state machine

`include "macros.vh"

module series_detector_me
(
    input logic  Clock,
    input logic  Rst,
    input logic  DataIn,
    output logic DetectValid

);

localparam IDLE = 1'b0;
localparam SO   = 1'b1;

logic State, next_State;

// State register
`DFF_SRST_VAL(State, next_State, Clock, Rst, IDLE)

always_comb begin
    case(State)
        IDLE: begin
            if(DataIn) next_State = SO;
            else       next_State = IDLE;
        end
        SO: begin
            if(DataIn) next_State = SO;
            else       next_State = IDLE;
        end
        default:       next_State = IDLE;
    endcase
end

// Mealy output: PreDetectValid depends on the state AND the current input,
// so while State == SO it follows DataIn combinationally (it can rise or
// glitch in the middle of a cycle, before the next clock edge).
// To avoid that, DetectValid is taken from a flop: it changes only on the
// rising edge of Clock, one cycle after the second '1' is seen.
logic PreDetectValid;
assign PreDetectValid = ((State == SO) && (DataIn == 1'b1)) ? 1'b1: 1'b0;

`DFF(DetectValid, PreDetectValid, Clock)

endmodule