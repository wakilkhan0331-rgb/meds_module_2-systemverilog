
module tb_divisible_by_3_fsm;

    logic clk;
    logic rst_n;
    logic serial_in;
    logic divisible;

    integer errors;
    integer running_value;
    integer expected_output;
    integer i;


    // DUT instantiation
    divisible_by_3_fsm dut (
        .clk       (clk),
        .rst_n     (rst_n),
        .serial_in (serial_in),
        .divisible (divisible)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end


    // Reset task
    task automatic reset_fsm;
        begin
            @(negedge clk);
            rst_n = 0;
            serial_in = 0;

            @(posedge clk);
            #1;

            @(negedge clk);
            rst_n = 1;
        end
    endtask


    // Task to send a binary sequence MSB first
    task automatic run_sequence(
        input logic [7:0] data,
        input integer length,
        input string sequence_name
    );

        begin
            reset_fsm();

            running_value = 0;

            $display("\n--- Testing %s ---", sequence_name);

            for (i = 0; i < length; i = i + 1) begin

                // Apply next bit at falling edge
                @(negedge clk);
                serial_in = data[length - 1 - i];

                // Update reference model
                running_value =
                    (running_value * 2) + serial_in;

                expected_output =
                    ((running_value % 3) == 0);

                // Check Mealy output before next rising edge
                #1;

                if (divisible !== expected_output[0]) begin

                    $error("[FAIL] %s, bit %0d, input=%b, value=%0d, output=%b, expected=%0d",
                           sequence_name,
                           i + 1,
                           serial_in,
                           running_value,
                           divisible,
                           expected_output);

                    errors = errors + 1;
                end
                else begin

                    $display("[PASS] %s, bit %0d, input=%b, value=%0d, divisible=%b",
                             sequence_name,
                             i + 1,
                             serial_in,
                             running_value,
                             divisible);
                end

                // Allow FSM to capture this bit
                @(posedge clk);
            end

            #1;
        end
    endtask


    // Main test
    initial begin

        rst_n = 0;
        serial_in = 0;
        errors = 0;

        $display(" Serial Binary Divisible-by-3 FSM Test");


        // Test 1: 110 = 6
        run_sequence(8'b00000110, 3, "110 (Decimal 6)");

        // Test 2: 101 = 5
        run_sequence(8'b00000101, 3, "101 (Decimal 5)");

        // Test 3: 1001 = 9
        run_sequence(8'b00001001, 4, "1001 (Decimal 9)");

        // Test 4: 111 = 7
        run_sequence(8'b00000111, 3, "111 (Decimal 7)");

        // Test 5: 11 = 3
        run_sequence(8'b00000011, 2, "11 (Decimal 3)");

        // Test 6: 0 = 0
        run_sequence(8'b00000000, 1, "0 (Decimal 0)");


        // Final result

        if (errors == 0)
            $display("[PASS] All test sequences passed.");
        else
            $display("[FAIL] Total errors = %0d", errors);

        $finish;

    end

endmodule

