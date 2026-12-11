
module tb_task9;

    // Common input
    logic [3:0] W;

    // Part A signals
    logic shift;
    logic [3:0] Y_fixed;
    logic k;

    // Part B signals
    logic [1:0] sel;
    logic [3:0] Y_rotate;

    // Expected values
    logic [3:0] expected_fixed;
    logic expected_k;
    logic [3:0] expected_rotate;

    // Test variables
    integer i, s;

    // Test patterns
    logic [3:0] test_values [0:2];

    // Instantiate Part A
    fixed_shifter dut_fixed (
        .W(W),
        .shift(shift),
        .Y(Y_fixed),
        .k(k)
    );

    // Instantiate Part B
    barrel_rotator dut_rotate (
        .W(W),
        .sel(sel),
        .Y(Y_rotate)
    );


    initial begin

        test_values[0] = 4'b1011;
        test_values[1] = 4'b1100;
        test_values[2] = 4'b0001;
        
        // PART A: FIXED RIGHT SHIFTER

        $display("");
        $display("PART A: FIXED RIGHT SHIFTER");

        for (i = 0; i < 3; i = i + 1) begin

            W = test_values[i];

            for (s = 0; s < 2; s = s + 1) begin

                shift = s[0];

                if (shift == 1'b1) begin
                    expected_fixed = {1'b0, W[3:1]};
                    expected_k = W[0];
                end
                else begin
                    expected_fixed = W;
                    expected_k = 1'b0;
                end

                #10;

                if ((Y_fixed !== expected_fixed) ||
                    (k !== expected_k)) begin

                    $display("[FAIL] W=%b shift=%b Y=%b k=%b",
                             W, shift, Y_fixed, k);

                    $fatal(1, "Part A failed");
                end
                else begin

                    $display("[PASS] W=%b shift=%b Y=%b k=%b",
                             W, shift, Y_fixed, k);
                end

            end
        end

        // PART B: BARREL ROTATOR

        $display("");
        $display("PART B: BARREL ROTATOR");

        for (i = 0; i < 3; i = i + 1) begin

            W = test_values[i];

            for (s = 0; s < 4; s = s + 1) begin

                sel = s[1:0];

                // Independent expected-value model
                case (sel)

                    2'b00:
                        expected_rotate = W;

                    2'b01:
                        expected_rotate = {W[0], W[3:1]};

                    2'b10:
                        expected_rotate = {W[1:0], W[3:2]};

                    2'b11:
                        expected_rotate = {W[2:0], W[3]};

                endcase

                #10;

                if (Y_rotate !== expected_rotate) begin

                    $display("[FAIL] W=%b sel=%b expected=%b actual=%b",
                             W, sel, expected_rotate, Y_rotate);

                    $fatal(1, "Part B failed");
                end
                else begin

                    $display("[PASS] W=%b sel=%b Y=%b",
                             W, sel, Y_rotate);
                end

            end
        end

        // FINAL RESULT

        $display("");
        $display("ALL TASK 9 TESTS PASSED!");
        $display("Part A: 6 tests passed");
        $display("Part B: 12 tests passed");
        $display("Total: 18 tests passed");

        $finish;

    end

endmodule

