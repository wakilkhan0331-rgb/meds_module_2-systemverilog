
module tb_majority;

    logic a, b, c;
    logic M;
    logic expected;

    integer i;

    majority_mux dut (
        .a(a),
        .b(b),
        .c(c),
        .M(M)
    );

    initial begin
        $display("Testing 3-bit Majority Function");

        for (i = 0; i < 8; i = i + 1) begin

            a = i[2];
            b = i[1];
            c = i[0];

            // Majority is 1 for minterms 3, 5, 6, 7
            expected = (i == 3) ||
                       (i == 5) ||
                       (i == 6) ||
                       (i == 7);

            #10;

            if (M !== expected) begin
                $display("[FAIL] abc=%b%b%b expected=%b actual=%b",
                         a, b, c, expected, M);
                $fatal(1, "Majority test failed");
            end
            else begin
                $display("[PASS] abc=%b%b%b M=%b",
                         a, b, c, M);
            end

        end

        $display("ALL MAJORITY TESTS PASSED!");

        $finish;

    end

endmodule

