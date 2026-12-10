// calculate number of ones in an input vector using tree adder

module num_of_ones #(parameter WIDTH = 32)
(
    input  logic [WIDTH-1:0]        vec_in,
    output logic [$clog2(WIDTH):0]  cnt_out
);


always_comb begin
    cnt_out = '0;
    for(int i=0; i<WIDTH; i++) begin      // loop range must be constant!!!!!!!!!!!!!!!
        if(vec_in[i]) begin
            cnt_out ++; // cnt_out = cnt_out +1'b1;
        end
    end
end



endmodule