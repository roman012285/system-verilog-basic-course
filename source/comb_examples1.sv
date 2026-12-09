module comb_examples1
(
    input  logic in_a,
    input  logic in_b,
    input  logic sel,
    output logic out_or,
    output logic out_xor,
    output logic out_mux,
    output logic out_spec
);

always_comb begin: block1
    out_spec = in_a ^ out_or;
end

always_comb begin: block2
    out_or  = in_a | in_b;
end

always_comb begin: block3
    out_mux = (sel) ? out_xor : out_spec;
end


assign out_xor = in_a ^ in_b;


endmodule