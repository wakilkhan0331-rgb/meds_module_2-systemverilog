
module tb_custom_sequence_counter;

    logic clk;
    logic rst_n;
    logic [2:0] count;

    integer i;
    integer pass_count;

    // Instantiate the design
    custom_sequence_counter dut (
        .clk(clk),
        .rst_n(rst_n),
        .count(count)
    );

    // Generate 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Expected sequence: 0, 1, 3, 4, 7
    function automatic logic [2:0] expected_state(input integer index);
        case (index % 5)
            0: expected_state = 3'b000;
            1: expected_state = 3'b001;
            2: expected_state = 3'b011;
            3: expected_state = 3'b100;
            4: expected_state = 3'b111;
            default: expected_state = 3'b000;
        endcase
    endfunction

    initial begin

        rst_n = 0;
        pass_count = 0;

        // Apply reset
        repeat (2) @(posedge clk);
        #1;

        if (count !== 3'b000) begin
            $error("[FAIL] Reset failed. Count = %b", count);
            $finish;
        end

        $display(" Custom Sequence Counter Verification");
        $display("--------------------------------------");
        $display("[PASS] Reset successful. Count = %b", count);

        // Release reset
        @(negedge clk);
        rst_n = 1;

        // Test 3 complete cycles = 15 transitions
        for (i = 1; i <= 15; i = i + 1) begin

            @(posedge clk);
            #1;

            // Check expected sequence
            if (count !== expected_state(i)) begin
                $error("[FAIL] Step %0d: Count = %b, Expected = %b",
                       i, count, expected_state(i));
                $finish;
            end

            // Check unused states
            if (count == 3'b010 ||
                count == 3'b101 ||
                count == 3'b110) begin

                $error("[FAIL] Unused state detected: %b", count);
                $finish;
            end

            $display("[PASS] Step %0d: Count = %b (%0d)",
                     i, count, count);

            pass_count = pass_count + 1;

            if (i % 5 == 0)
                $display("---- Cycle %0d completed ----", i / 5);

        end

        $display("[PASS] All %0d transitions verified.", pass_count);
        $display("[PASS] Three complete cycles verified.");
        $display("[PASS] No unused state detected.");

        $finish;

    end

endmodule

