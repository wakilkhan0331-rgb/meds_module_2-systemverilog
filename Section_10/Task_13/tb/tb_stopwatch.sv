
`timescale 1ns/1ps

module tb_stopwatch;

    localparam integer SIM_DIV_COUNT = 2;

    logic clk;
    logic clr;

    logic [3:0] minutes;
    logic [3:0] seconds_tens;
    logic [3:0] seconds_ones;
    logic [3:0] tenths;

    integer expected_minutes;
    integer expected_seconds_tens;
    integer expected_seconds_ones;
    integer expected_tenths;

    integer i;

    // DUT instantiation
    stopwatch #(
        .DIV_COUNT(SIM_DIV_COUNT)
    ) dut (
        .clk(clk),
        .clr(clr),
        .minutes(minutes),
        .seconds_tens(seconds_tens),
        .seconds_ones(seconds_ones),
        .tenths(tenths)
    );

    // 10 ns clock period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        // Initialize expected values
        expected_minutes = 0;
        expected_seconds_tens = 0;
        expected_seconds_ones = 0;
        expected_tenths = 0;

        clr = 1'b1;

        $display("------------------------------------------");
        $display("       4-DIGIT STOPWATCH TEST");
        $display("------------------------------------------");

        // Apply clear for two clock edges
        repeat (2) @(posedge clk);
        #1;

        if ({minutes, seconds_tens,
             seconds_ones, tenths} !== 16'h0000)
            $fatal(1, "FAIL: Clear operation failed");

        $display("[PASS] Clear operation: 0:00:0");

        // Release clear away from the rising edge
        @(negedge clk);
        clr = 1'b0;

        // Run through 600 stopwatch ticks (one full minute)
        for (i = 1; i <= 600; i = i + 1) begin

            // Wait for one complete divider interval
            repeat (SIM_DIV_COUNT) @(posedge clk);
            #1;

            // Update expected tenths
            if (expected_tenths == 9) begin

                expected_tenths = 0;

                // Update expected seconds ones
                if (expected_seconds_ones == 9) begin

                    expected_seconds_ones = 0;

                    // Update expected seconds tens
                    if (expected_seconds_tens == 5) begin

                        expected_seconds_tens = 0;
                        expected_minutes =
                            expected_minutes + 1;

                    end
                    else begin
                        expected_seconds_tens =
                            expected_seconds_tens + 1;
                    end

                end
                else begin
                    expected_seconds_ones =
                        expected_seconds_ones + 1;
                end

            end
            else begin
                expected_tenths = expected_tenths + 1;
            end

            // Compare DUT outputs with expected values
            if ((minutes !== expected_minutes[3:0]) ||
                (seconds_tens !== expected_seconds_tens[3:0]) ||
                (seconds_ones !== expected_seconds_ones[3:0]) ||
                (tenths !== expected_tenths[3:0])) begin

                $display("Expected: %0d:%0d%0d:%0d",
                    expected_minutes,
                    expected_seconds_tens,
                    expected_seconds_ones,
                    expected_tenths);

                $display("Actual:   %0d:%0d%0d:%0d",
                    minutes, seconds_tens,
                    seconds_ones, tenths);

                $fatal(1, "FAIL: Stopwatch mismatch at tick %0d", i);

            end

            // Report tenths rollover boundaries
            if (expected_tenths == 0) begin

                $display("[PASS] Tick %0d: %0d:%0d%0d:%0d",
                    i, minutes, seconds_tens,
                    seconds_ones, tenths);

            end

        end

        // Final one-minute rollover check
        if ((minutes !== 4'd1) ||
            (seconds_tens !== 4'd0) ||
            (seconds_ones !== 4'd0) ||
            (tenths !== 4'd0)) begin

            $fatal(1, "FAIL: One-minute rollover incorrect");

        end

        $display("[PASS] All 600 stopwatch ticks verified");
        $display("[PASS] Tenths rollover verified");
        $display("[PASS] 0:59:9 -> 1:00:0 verified");
        $display("FINAL TIME = %0d:%0d%0d:%0d",
            minutes, seconds_tens, seconds_ones, tenths);
        $display("ALL STOPWATCH TESTS PASSED!");

        $finish;

    end

endmodule

