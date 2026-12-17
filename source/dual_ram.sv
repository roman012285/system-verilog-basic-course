/********************************************************
// dual RAM
//
// Dual port RAM of size num_of_entries x data_width.
// The whole circuit is parametric (num_of_entries, data_width).
//
// Features:
//   1. Two addresses can be read at the same time (addr_a, addr_b)
//   2. Only one address can be written (addr_a)
//   3. Writing is done when we = 1
//
// Ports:
//   clock    - clock
//   we       - write enable (1 bit)
//   data_in  - data to write             (data_width bits)
//   addr_a   - address of port A         ($clog2(num_of_entries) bits)
//   addr_b   - address of port B         ($clog2(num_of_entries) bits)
//   data_a   - data read from port A     (data_width bits)
//   data_b   - data read from port B     (data_width bits)
//
// Write (we = 1):
//   on the clock rising edge, data_in is written to address addr_a
//   mem[addr_a] <= data_in
//
// Read (we = 0):
//   data_a = mem[addr_a]
//   data_b = mem[addr_b]
//*********************************************************/

module dual_ram #(parameter NUM_OF_ENTRIES = 16, ENTRY_WIDTH = 8)
(
    input logic                              Clk,
    input logic                              We,
    input logic [$clog2(NUM_OF_ENTRIES)-1:0] addr_a,
    input logic [$clog2(NUM_OF_ENTRIES)-1:0] addr_b,
    input logic [ENTRY_WIDTH-1:0]            data_in,
    output logic [ENTRY_WIDTH-1:0]           data_a, //output
    output logic [ENTRY_WIDTH-1:0]           data_b  // output
);

logic [ENTRY_WIDTH-1:0] ram_mem [NUM_OF_ENTRIES-1:0];  //[0:NUM_OF_ENTRIES-1]

// `DFF_EN(ram_mem[addr_a], data_in, Clk, We)
always_ff @(posedge Clk) begin
    if(We) begin
        ram_mem[addr_a] <= data_in;
    end
end

assign data_a = ram_mem[addr_a];
assign data_b = ram_mem[addr_b];


endmodule