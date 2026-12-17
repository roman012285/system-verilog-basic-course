module rom_16_8_tb();


logic [3:0] addr_data;
logic [7:0] data_out;

rom_16_8 rom_16_8
(
    .addr_data(addr_data),
    .data_out(data_out)
);


initial begin
    addr_data = 4'h2;
    #10

    addr_data = 4'h7;
    #10

    $finish();
end


endmodule