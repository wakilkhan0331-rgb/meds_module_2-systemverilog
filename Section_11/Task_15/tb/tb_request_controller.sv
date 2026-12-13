
module tb_request_controller;

    logic clk;
    logic rst_n;

    logic start;
    logic cancel;

    logic busy;
    logic done;

    integer errors;


    // DUT instantiation
    request_controller dut (
        .clk    (clk),
        .rst_n  (rst_n),
        .start  (start),
        .cancel (cancel),
        .busy   (busy),
        .done   (done)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Task to check outputs
    task automatic check_outputs(
        input logic expected_busy,
        input logic expected_done,
        input string test_name
    );
        begin
            if ((busy !== expected_busy) ||
                (done !== expected_done)) begin

                $error("[FAIL] %s: busy=%b done=%b, expected busy=%b done=%b",
                       test_name, busy, done,
                       expected_busy, expected_done);

                errors = errors + 1;
            end
            else begin
                $display("[PASS] %s: busy=%b done=%b",
                         test_name, busy, done);
            end
        end
    endtask

    // Main test sequence
    initial begin

        rst_n  = 0;
        start  = 0;
        cancel = 0;
        errors = 0;

        $display(" Request Controller FSM Verification");

        // Reset test
        repeat (2) @(posedge clk);
        #1;

        check_outputs(0, 0, "Reset / IDLE");


        @(negedge clk);
        rst_n = 1;

        // TEST 1: Normal request processing

        $display("\n--- TEST 1: Normal Processing ---");

        // Request starts
        @(negedge clk);
        start = 1;

        @(posedge clk);
        #1;
        check_outputs(1, 0, "BUSY1");

        // Remove start request
        @(negedge clk);
        start = 0;

        // Second processing cycle
        @(posedge clk);
        #1;
        check_outputs(1, 0, "BUSY2");

        // Processing completes
        @(posedge clk);
        #1;
        check_outputs(0, 1, "DONE");

        // Return to IDLE
        @(posedge clk);
        #1;
        check_outputs(0, 0, "Return to IDLE");

        // TEST 2: Cancel during BUSY

        $display("\n--- TEST 2: Cancellation ---");

        // Start another request
        @(negedge clk);
        start = 1;

        @(posedge clk);
        #1;
        check_outputs(1, 0, "BUSY1 before cancel");

        @(negedge clk);
        start = 0;

        // Enter second BUSY cycle
        @(posedge clk);
        #1;
        check_outputs(1, 0, "BUSY2 before cancel");

        // Assert cancel during BUSY2
        @(negedge clk);
        cancel = 1;

        @(posedge clk);
        #1;
        check_outputs(0, 0, "IDLE after cancel");

        // Remove cancel
        @(negedge clk);
        cancel = 0;

        @(posedge clk);
        #1;
        check_outputs(0, 0, "IDLE after cancel removed");

        // Final result

        if (errors == 0)
            $display("[PASS] All FSM tests passed.");
        else
            $display("[FAIL] Total errors = %0d", errors);

        $finish;

    end

endmodule

