
`include "macros.vh"

module gate_ctrl
import gen_package::*;
(
    input logic             Clock,
    input logic             Rst,
    input var t_gate_sensor GateSensor,
    input logic             Tick,
    output logic            Light,
    output logic            TimerRst,
    output var t_gate_motor GateMotor
);

t_states_gate State, next_State;
logic [3:0] Cnt, next_Cnt;

// state register
`DFF_SRST_VAL(State, next_State, Clock, Rst, CLOSED)

always_comb begin: states_transition_logic
    next_State = State;
    case(State)
        CLOSED:  if(GateSensor.near)                         next_State = OPENING;
        OPENING: if(GateSensor.OpenDone)                     next_State = OPEN; 
        OPEN:    if(GateSensor.Pass)                         next_State = WAIT;
        WAIT:    if(Tick && (Cnt == 4'h9))                   next_State = CLOSING;
        CLOSING: if(GateSensor.Obstacle || GateSensor.near)  next_State = OPENING;
                 else if(GateSensor.ClosedDone)              next_State = CLOSED;
        default:                                             next_State = CLOSED;
    endcase
end

`DFF(Cnt, next_Cnt, Clock) 

always_comb begin: counter_logic
    if(State != WAIT || GateSensor.Pass || Rst) next_Cnt = '0;
    else if(Tick)                               next_Cnt = Cnt + 1;
    else                                        next_Cnt = Cnt;
end

// restart the timer when entering WAIT, or on Pass while in WAIT
assign TimerRst = GateSensor.Pass && ((State == OPEN) || (State == WAIT));

assign GateMotor.motor_open   = (State == OPENING);
assign GateMotor.motor_closed = (State == CLOSING);

assign Light = GateMotor.motor_open | GateMotor.motor_closed;

endmodule