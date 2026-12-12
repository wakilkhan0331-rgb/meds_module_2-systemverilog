
module tb_up_down_counter;

    logic clk;
    logic rst_n;
    logic up_down;

    logic [3:0] count;

    integer i;
    up_down_counter dut (
        .clk(clk),
        .rst_n(rst_n),
        .up_down(up_down),
        .count(count)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin

        // Initial values
        rst_n = 1'b1;
        up_down = 1'b1;

        $display("4-BIT UP-DOWN COUNTER TEST");

        #2;
        rst_n = 1'b0;

        #1;

        if (count !== 4'b0000)
            $fatal(1, "FAIL: Initial asynchronous reset");

        $display("[PASS] Initial asynchronous reset: count=%b",
                 count);

        // Release reset
        @(negedge clk);
        rst_n = 1'b1;

        $display("");
        $display("TEST 2: COUNT UP TO 3");

        up_down = 1'b1;

        for (i = 1; i <= 3; i = i + 1) begin

            @(posedge clk);
            #1;

            if (count !== i[3:0])
                $fatal(1, "FAIL: Initial count-up");

            $display("[PASS] Count up: count=%b", count);

        end

        $display("");
        $display("TEST 3: MID-COUNT ASYNCHRONOUS RESET");

        @(negedge clk);
        rst_n = 1'b0;

        #1;

        if (count !== 4'b0000)
            $fatal(1, "FAIL: Reset did not clear immediately");

        $display("[PASS] Counter cleared immediately between clocks: count=%b",
                 count);

        @(negedge clk);
        rst_n = 1'b1;



        $display("");
        $display("TEST 4: COUNT UP AND WRAPAROUND");

        up_down = 1'b1;

        // Counter is zero after reset
        for (i = 1; i <= 16; i = i + 1) begin

            @(posedge clk);
            #1;

            if (count !== i[3:0])
                $fatal(1, "FAIL: Count-up/wraparound at step %0d",
                       i);

            if (i == 15)
                $display("[PASS] Maximum count reached: %b", count);

            else if (i == 16)
                $display("[PASS] Upward wraparound 15 -> 0: %b",
                         count);

            else
                $display("[PASS] Count up: %b", count);

        end



        $display("");
        $display("TEST 5: COUNT DOWN AND WRAPAROUND");

        up_down = 1'b0;

        // Counter is zero after the up-count sequence
        for (i = 1; i <= 16; i = i + 1) begin

            @(posedge clk);
            #1;

            if (count !== (4'd0 - i[3:0]))
                $fatal(1, "FAIL: Count-down/wraparound at step %0d",
                       i);

            if (i == 1)
                $display("[PASS] Downward wraparound 0 -> 15: %b",
                         count);

            else if (i == 16)
                $display("[PASS] Count down to zero: %b", count);

            else
                $display("[PASS] Count down: %b", count);

        end


        $display("");
        $display("ALL COUNTER TESTS PASSED!");

        $finish;

    end

endmodule

