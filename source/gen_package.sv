package gen_package;

typedef enum logic[1:0] {
    IDLE = 2'b00, 
    FO   = 2'b01,
    SO   = 2'b10     
} t_states;

typedef enum {
    CLOSED,   
    OPENING,  
    OPEN,     
    WAIT,     
    CLOSING   
} t_states_gate;

typedef struct packed {
    logic near;
    logic OpenDone;
    logic Pass;
    logic ClosedDone;
    logic Obstacle;
     
} t_gate_sensor;

typedef struct packed {
    logic motor_closed;
    logic motor_open;
} t_gate_motor;

endpackage



