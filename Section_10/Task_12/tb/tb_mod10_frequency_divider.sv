
`timescale 1ns/1ps

module tb_mod10_frequency_divider;

    logic clk;
    logic rst_n;
    logic div_pulse;

    integer input_edge_count;
    integer previous_pulse_edge;
    integer current_pulse_edge;
    integer measured_ratio;
    integer test_count;

    // DUT instantiation
    mod10_frequency_divider dut (
        .clk(clk),
        .rst_n(rst_n),
        .div_pulse(div_pulse)
    );

    // Generate 10 ns clock period
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Count input clock rising edges
    initial begin
        input_edge_count = 0;
    end

    always @(posedge clk) begin
        if (rst_n)
            input_edge_count = input_edge_count + 1;
    end

    // Main test
    initial begin

        rst_n = 1'b0;
        previous_pulse_edge = 0;
        current_pulse_edge = 0;
        measured_ratio = 0;
        test_count = 0;

        $display("  MODULO-10 FREQUENCY DIVIDER TEST");
        
        // Apply reset
        #12;
        rst_n = 1'b1;

        $display("Reset released. Starting verification...");

        @(posedge div_pulse);
        previous_pulse_edge = input_edge_count;

        $display("First output pulse at input edge %0d",
                 previous_pulse_edge);

        // Check two successive output pulse intervals
        repeat (2) begin

            @(posedge div_pulse);

            current_pulse_edge = input_edge_count;

            measured_ratio =
                current_pulse_edge - previous_pulse_edge;

            test_count = test_count + 1;

            $display("Output pulse %0d at input edge %0d",
                     test_count + 1, current_pulse_edge);

            $display("Measured input clock edges = %0d",
                     measured_ratio);

            if (measured_ratio == 10) begin
                $display("[PASS] Frequency division ratio is exactly 10");
            end
            else begin
                $error("[FAIL] Expected 10 input edges, got %0d",
                       measured_ratio);
                $fatal(1, "Frequency divider verification failed!");
            end

            previous_pulse_edge = current_pulse_edge;

        end

        $display("ALL TESTS PASSED!");
        $display("Verified intervals: %0d", test_count);

        $finish;

    end

endmodule

