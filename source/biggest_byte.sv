// INPUT: 512 bits
// OUTPUT: biggest byte + the index

parameter BYTE = 8;

module biggest_byte #(parameter WIDTH = 512)
(
    input [WIDTH-1:0]                      data_in,
    output logic [BYTE-1:0]                biggest,
    output logic [$clog2(WIDTH/BYTE)-1:0]  index,
    output logic                           valid
);

always_comb begin
    biggest = '0;    
    index   = '0;
    valid   = '0;
    for(int i_byte=0; i_byte < WIDTH/BYTE ; i_byte++) begin
        if($signed(data_in[(8*i_byte+8)-1 -: 8]) > $signed(biggest)) begin
            index   = i_byte;
            biggest = data_in[(8*i_byte+8)-1 -: 8];
            valid   = 1'b1;
        end
    end
end


endmodule