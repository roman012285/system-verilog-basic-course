// ROM 16x8

module rom_16_8
(
    input logic [3:0]   addr_data,
    output logic [7:0] data_out
);


logic [7:0] mem [15:0];

always_comb begin
    mem[0]  = 8'h01;
    mem[1]  = 8'h02;
    mem[2]  = 8'h06;
    mem[3]  = 8'h38;
    mem[4]  = 8'h24;
    mem[5]  = 8'h16;
    mem[6]  = 8'hE8;
    mem[7]  = 8'hE9;
    mem[8]  = 8'h7D;
    mem[9]  = 8'hF3;
    mem[10] = 8'hDA;
    mem[11] = 8'h89;
    mem[12] = 8'hEF;
    mem[13] = 8'h67;
    mem[14] = 8'h51;
    mem[15] = 8'hA0;
end

assign data_out = mem[addr_data];
endmodule