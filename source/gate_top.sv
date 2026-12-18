// ============================================================================
// gate_ctrl - interface
// ----------------------------------------------------------------------------
//   Inputs:
//     Clock        - system clock
//     Rst          - synchronous reset, puts the FSM in CLOSED
//     Near         - a vehicle is approaching the gate
//     OpenDone     - the gate has finished opening (end-of-travel sensor)
//     Pass         - the vehicle has passed through the gate
//     Tick         - one-cycle pulse from the timer, used to count wait time
//     ClosedDone   - the gate has finished closing (end-of-travel sensor)
//     Obstacle     - something is blocking the gate while it closes
//   Outputs:
//     Light        - warning light, on (1) while the gate is moving
//                   (OPENING and CLOSING states)
//     motor_closed - Close motor signals
//     motor_open   - open motor signal
// ============================================================================


module gate_top
import gen_package::*;
#(parameter N_CYC = 1000000)
(
    input logic             Clock,
    input logic             Rst,
    input var t_gate_sensor GateSensor,
    output logic            Light,
    output var t_gate_motor GateMotor 
);


logic Tick;
logic TimerRst;

gate_ctrl gate_ctrl
(
    .Clock     (Clock),
    .Rst       (Rst),
    .GateSensor(GateSensor),
    .Tick      (Tick),
    .Light     (Light),
    .TimerRst  (TimerRst),
    .GateMotor (GateMotor)  
);

timer #(.CYC_NUM_CNT(N_CYC)) timer
(
    .Clock(Clock),
    .Rst  (Rst || TimerRst),
    .Tick (Tick)
);


endmodule