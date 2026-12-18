module gate_top_tb();
import gen_package::*;

logic         clk;
logic         Rst;
t_gate_sensor Sensor;
logic         Light;
t_gate_motor  Motor;

localparam CLK_PERIOD = 10;
localparam N_CYC      = 10;

t_states_gate State_tb;
assign State_tb = gate_top_inst.gate_ctrl.State;

gate_top #(.N_CYC(N_CYC)) gate_top_inst
(
    .Clock      (clk),
    .Rst        (Rst),
    .GateSensor (Sensor),
    .Light      (Light),
    .GateMotor  (Motor)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);
    clk = ~clk;
end

initial begin: main_logic
    Sensor = '0;
    Rst    = 1;
    #(5*CLK_PERIOD)
    Rst    = 0;
    #(5*CLK_PERIOD)

    // ---- normal flow: CLOSED -> OPENING -> OPEN -> WAIT -> CLOSING -> CLOSED
    Sensor.near = 1;           // car is near -> OPENING
    #(CLK_PERIOD)
    Sensor.near = 0;
    #(5*CLK_PERIOD)

    Sensor.OpenDone = 1;       // gate opened -> OPEN
    #(CLK_PERIOD)
    Sensor.OpenDone = 0;
    #(5*CLK_PERIOD)

    Sensor.Pass = 1;           // car passed -> WAIT
    #(CLK_PERIOD)
    Sensor.Pass = 0;

    wait(Motor.motor_closed);  // WAIT ends after 10 ticks -> CLOSING
    #(5*CLK_PERIOD)

    // ---- obstacle while closing: CLOSING -> OPENING
    Sensor.Obstacle = 1;
    #(CLK_PERIOD)
    Sensor.Obstacle = 0;
    #(5*CLK_PERIOD)

    Sensor.OpenDone = 1;       // -> OPEN
    #(CLK_PERIOD)
    Sensor.OpenDone = 0;
    #(5*CLK_PERIOD)

    Sensor.Pass = 1;           // -> WAIT
    #(CLK_PERIOD)
    Sensor.Pass = 0;

    wait(Motor.motor_closed);  // -> CLOSING
    #(5*CLK_PERIOD)

    Sensor.ClosedDone = 1;     // gate closed -> CLOSED
    #(CLK_PERIOD)
    Sensor.ClosedDone = 0;
    #(5*CLK_PERIOD)

    $display("simulation done");
    $finish();
end

parameter V_TIMEOUT = (1000*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
