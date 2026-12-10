//**********************************************************
// INPUTS:  data_a, data_b parametrized width
// INPUTS:  sign 1 bit width
// OUTPUTS: > = <
// Author:  Roman Gilgor
// Date  :  xx/xx/2026
//**********************************************************
// description:
// Parametrized signed/unsigned comparator. 
//**********************************************************

parameter WIDTH = 4;
module sign_cmp
(
    input  logic [WIDTH-1:0] data_a,
    input  logic [WIDTH-1:0] data_b,
    input  logic             sign,
    output logic             a_greater,
    output logic             equal,
    output logic             a_smaller

);

always_comb begin
    a_greater = '0;
    equal     = '0;
    a_smaller = '0;
    if(sign) begin: signed_logic
        if($signed(data_a) > $signed(data_b)) begin
            a_greater  = 1'b1;
        end
        else if($signed(data_a) < $signed(data_b)) begin
            a_smaller = 1'b1;
        end
        else begin
            equal = 1'b1;
        end
    end
    else begin: unsigned_logic
        if(data_a > data_b) begin
            a_greater  = 1'b1;
        end
        else if(data_a < data_b) begin
            a_smaller = 1'b1;
        end
        else begin
            equal = 1'b1;
        end
    end
end


endmodule