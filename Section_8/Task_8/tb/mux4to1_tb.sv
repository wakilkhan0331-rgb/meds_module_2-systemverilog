
module mux4to1_tb;

    logic a, b, c;
    logic F;
    logic expected;

    integer i;

    // Instantiate the design
    boolean_function mux4to1_dut (
        .a(a),
        .b(b),
        .c(c),
        .F(F)
    );

    initial begin

        $display("Testing F = Sum m(1,2,3,6,7)");

        for (i = 0; i < 8; i = i + 1) begin

            a = i[2];
            b = i[1];
            c = i[0];

            expected = (i == 1) ||
                       (i == 2) ||
                       (i == 3) ||
                       (i == 6) ||
                       (i == 7);

            #10;

            if (F !== expected) begin
                $display("[FAIL] minterm=%0d abc=%b%b%b expected=%b actual=%b",
                         i, a, b, c, expected, F);
                $fatal(1, "Boolean function test failed");
            end
            else begin
                $display("[PASS] minterm=%0d abc=%b%b%b F=%b",
                         i, a, b, c, F);
            end

        end

        $display("ALL 8 TESTS PASSED!");

        $finish;

    end

endmodule

