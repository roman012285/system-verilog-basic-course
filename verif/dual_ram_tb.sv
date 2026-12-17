module dual_ram_tb();


localparam NUM_OF_ENTRIES = 16;
localparam ENTRY_WIDTH    = 8;
localparam ADDR_WIDTH     = $clog2(NUM_OF_ENTRIES);

logic                   clk;
logic                   We;
logic [ADDR_WIDTH-1:0]  addr_a;
logic [ADDR_WIDTH-1:0]  addr_b;
logic [ENTRY_WIDTH-1:0] data_in;
logic [ENTRY_WIDTH-1:0] data_a;
logic [ENTRY_WIDTH-1:0] data_b;

localparam CLK_PERIOD = 10;

dual_ram #(.NUM_OF_ENTRIES(NUM_OF_ENTRIES), .ENTRY_WIDTH(ENTRY_WIDTH)) dual_ram_inst
(
    .Clk     (clk),
    .We      (We),
    .addr_a  (addr_a),
    .addr_b  (addr_b),
    .data_in (data_in),
    .data_a  (data_a),
    .data_b  (data_b)
);

// clk generation
initial clk = 0;
always begin
    #(CLK_PERIOD/2);  // 0, 5 , 15, 20
    clk = ~clk;
end

// write one value: set the inputs, it is written on the next rising edge
task automatic write(input logic [ADDR_WIDTH-1:0] addr, input logic [ENTRY_WIDTH-1:0] data);
    We      = 1;
    addr_a  = addr;
    data_in = data;
    #(CLK_PERIOD);
    $display("%0t: write mem[%0d] = %h", $time, addr, data);
endtask

// read two addresses (port A and port B), the read is combinational
task automatic read(input logic [ADDR_WIDTH-1:0] a, input logic [ADDR_WIDTH-1:0] b);
    We     = 0;
    addr_a = a;
    addr_b = b;
    #(CLK_PERIOD);
    $display("%0t: read  mem[%0d] = %h   mem[%0d] = %h", $time, a, data_a, b, data_b);
endtask

initial begin
    $timeformat(-9, 0, " ns", 0);  // print %t in ns
    // inputs change 1 ns before the rising edge (4, 14, 24, ...)
    We      = 0;
    addr_a  = '0;
    addr_b  = '0;
    data_in = '0;
    #(CLK_PERIOD/2-1); // 4

    // write 4 values
    write(4'd0,  8'hA5);
    write(4'd3,  8'h3C);
    write(4'd7,  8'hF0);
    write(4'd12, 8'h5A);

    // read them back, two at a time (port A and port B)
    read(4'd0, 4'd3);   // A5, 3C
    read(4'd7, 4'd12);  // F0, 5A
    read(4'd12, 4'd0);  // 5A, A5

    // read an address that was never written -> xx
    read(4'd5, 4'd3);   // xx, 3C

    $display("simulation finished");
    $finish();

end

parameter V_TIMEOUT = (100*CLK_PERIOD);
initial begin
    #V_TIMEOUT
    $display("timeout reached");
    $finish();
end

endmodule
