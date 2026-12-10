//// calculate number of ones in an input vec_intor using parallel

module par_num_of_ones
(
    input  logic [31:0] vec_in,
    output logic [5:0]  cnt_out
);

logic [7:0] tree3, tree2, tree1, tree0;

always_comb begin
    tree0 = '0;
    tree1 = '0;
    tree2 = '0;
    tree3 = '0;
    for(int i=0; i<8; i++) begin      
        if(vec_in[i]) begin
            tree0 ++;
        end
        if(vec_in[i+8]) begin
            tree1++;
        end
        if(vec_in[i+16]) begin
            tree2 ++;
        end
        if(vec_in[i+24]) begin
            tree3++;
        end
    end
end

assign cnt_out = tree0 + tree1 + tree2 + tree3;


endmodule