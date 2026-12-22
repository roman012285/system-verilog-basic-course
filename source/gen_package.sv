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


// fifo 
localparam WIDTH    = 8;           // data width in bits, default 8
localparam DEPTH    = 16;          // number of entries (>= 2), default 16
localparam AF_LEVEL = DEPTH - 2;   // AlmostFull  when count >= AF_LEVEL, default DEPTH-2
localparam AE_LEVEL = 2;           // AlmostEmpty when count <= AE_LEVEL, default 2


typedef logic [WIDTH-1:0]         t_fifo_data_width;
typedef logic [$clog2(DEPTH)-1:0] t_fifo_addr_width;
endpackage



