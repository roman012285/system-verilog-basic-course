// Testbench for gates module
`timescale 1ns/1ps

module gates_tb;

    logic a, b;
    logic y_and, y_or, y_xor, y_nand, y_nor, y_not;
    int   errors = 0;

    gates dut (
        .a(a), .b(b),
        .y_and(y_and), .y_or(y_or), .y_xor(y_xor),
        .y_nand(y_nand), .y_nor(y_nor), .y_not(y_not)
    );

    initial begin
        $display(" a b | and or xor nand nor not");
        for (int i = 0; i < 4; i++) begin
            {a, b} = i[1:0];
            #10;
            $display(" %b %b |  %b   %b   %b    %b    %b   %b",
                     a, b, y_and, y_or, y_xor, y_nand, y_nor, y_not);

            if (y_and  !== (a & b))    errors++;
            if (y_or   !== (a | b))    errors++;
            if (y_xor  !== (a ^ b))    errors++;
            if (y_nand !== ~(a & b))   errors++;
            if (y_nor  !== ~(a | b))   errors++;
            if (y_not  !== ~a)         errors++;
        end

        if (errors == 0) $display("PASS: all tests passed");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

endmodule
