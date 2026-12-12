
`timescale 1ns/1ps

module tb_reset_synchroniser;

    logic clk;
    logic rst_n_async;
    logic rst_n_sync;

    integer test_count = 0;

    // DUT instantiation
    reset_synchroniser dut (
        .clk(clk),
        .rst_n_async(rst_n_async),
        .rst_n_sync(rst_n_sync)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic check_async_assert;
        begin
            #0.1;

            if (rst_n_sync !== 1'b0)
                $fatal(1, "FAIL: Reset did not assert immediately");

            if (dut.sync_ff1 !== 1'b0 ||
                dut.sync_ff2 !== 1'b0)
                $fatal(1, "FAIL: Synchroniser stages did not clear");

            test_count++;
            $display("[PASS] Immediate asynchronous assertion at %0t",
                     $time);
        end
    endtask

    // Check two-edge deassertion sequence.
    // Call after rst_n_async has become 1.
    task automatic check_two_edge_release;
        begin
            // First rising edge after release
            @(posedge clk);
            #0.1;

            if (rst_n_sync !== 1'b0)
                $fatal(1, "FAIL: Output released after only one edge");

            if (dut.sync_ff1 !== 1'b1 ||
                dut.sync_ff2 !== 1'b0)
                $fatal(1, "FAIL: Incorrect first-stage sequence");

            $display("[PASS] First edge: FF1=1, FF2=0, output=0");

            // Second rising edge after release
            @(posedge clk);
            #0.1;

            if (rst_n_sync !== 1'b1)
                $fatal(1, "FAIL: Output did not release after two edges");

            if (dut.sync_ff2 !== 1'b1)
                $fatal(1, "FAIL: Second stage did not become 1");

            test_count++;
            $display("[PASS] Second edge: FF1=1, FF2=1, output=1");
        end
    endtask


    initial begin

        $display("2-FLOP RESET SYNCHRONISER TEST");

        rst_n_async = 1'b1;
        #2;
        rst_n_async = 1'b0;

        check_async_assert();

        // Release at 12 ns; next rising edge is at 15 ns
        #10;
        rst_n_async = 1'b1;

        $display("");
        $display("TEST 2: Release between clock edges");

        check_two_edge_release();

        #2;
        rst_n_async = 1'b0;

        $display("");
        $display("TEST 3: Assert reset during operation");

        check_async_assert();

        @(negedge clk);
        #4;
        rst_n_async = 1'b1;

        $display("");
        $display("TEST 4: Release just before rising edge");

        check_two_edge_release();
    

        // Assert reset again first
        #2;
        rst_n_async = 1'b0;
        check_async_assert();

        // Release using a nonblocking assignment at posedge.
        // The DUT sees reset low on this edge.
        @(posedge clk);
        rst_n_async <= 1'b1;

        $display("");
        $display("TEST 5: Release at a rising clock edge");

        check_two_edge_release();


        #2;
        rst_n_async = 1'b0;

        $display("");
        $display("TEST 6: Final asynchronous assertion");

        check_async_assert();



        $display("");
        $display("ALL RESET SYNCHRONISER TESTS PASSED!");
        $display("Checks completed: %0d", test_count);

        $finish;

    end

endmodule

