module or_gate
(
    input  logic [7:0] in_a,
    output logic       out_or
);

always_comb begin
    out_or = '0;
    for(int i=0 ; i<8; i++) begin
        out_or |= in_a[i]; //out_or | in_a[i];
    end
end

endmodule