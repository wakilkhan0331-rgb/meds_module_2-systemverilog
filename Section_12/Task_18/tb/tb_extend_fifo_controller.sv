
`timescale 1ns/1ps

module tb_extend_fifo_controller;

    localparam int ADDR_WIDTH = 3;
    localparam int DATA_WIDTH = 8;
    localparam int DEPTH = (1 << ADDR_WIDTH);

    logic clk;
    logic rst_n;

    logic wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic wr_ready;

    logic rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic rd_valid;

    logic full;
    logic empty;
    logic almost_full;
    logic almost_empty;
    logic [ADDR_WIDTH:0] count;

    // Independent reference queue
    logic [DATA_WIDTH-1:0] expected_queue[$];

    int pass_count = 0;

    // DUT
   

    extend_fifo_controller #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),

        .wr_en(wr_en),
        .wr_data(wr_data),
        .wr_ready(wr_ready),

        .rd_en(rd_en),
        .rd_data(rd_data),
        .rd_valid(rd_valid),

        .full(full),
        .empty(empty),
        .almost_full(almost_full),
        .almost_empty(almost_empty),
        .count(count)
    );

    // CLOCK
   

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // STATUS CHECKER

    task automatic check_status(input string message);

        if (count != expected_queue.size())
            $fatal(1, "[FAIL] %s: count mismatch", message);

        if (empty !== (expected_queue.size() == 0))
            $fatal(1, "[FAIL] %s: EMPTY incorrect", message);

        if (full !== (expected_queue.size() == DEPTH))
            $fatal(1, "[FAIL] %s: FULL incorrect", message);

        if (almost_full !==
            (expected_queue.size() >= DEPTH-1))
            $fatal(1, "[FAIL] %s: ALMOST_FULL incorrect", message);

        if (almost_empty !==
            (expected_queue.size() <= 1))
            $fatal(1, "[FAIL] %s: ALMOST_EMPTY incorrect", message);

        if (wr_ready !== !full)
            $fatal(1, "[FAIL] %s: WR_READY incorrect", message);

        if (rd_valid !== !empty)
            $fatal(1, "[FAIL] %s: RD_VALID incorrect", message);

        pass_count++;

        $display(
            "[PASS] %s | count=%0d AF=%0b AE=%0b full=%0b empty=%0b",
            message, count, almost_full, almost_empty, full, empty
        );

    endtask

    // RESET

    task automatic reset_fifo;

        wr_en = 0;
        rd_en = 0;
        wr_data = '0;

        expected_queue.delete();

        // Asynchronous active-low reset
        rst_n = 0;
        #1;

        if (count !== 0 ||
            full !== 0 ||
            empty !== 1 ||
            almost_full !== 0 ||
            almost_empty !== 1)
            $fatal(1, "[FAIL] Reset status incorrect");

        if (wr_ready !== 1 || rd_valid !== 0)
            $fatal(1, "[FAIL] Reset handshake incorrect");

        $display("[PASS] Asynchronous reset");

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        @(posedge clk);
        #1;

        check_status("After reset");

    endtask

    // TRANSACTION TASK

    task automatic apply_cycle(
        input logic do_wr,
        input logic [DATA_WIDTH-1:0] data_in,
        input logic do_rd
    );

        bit accepted_write;
        bit accepted_read;

        @(negedge clk);

        wr_en = do_wr;
        wr_data = data_in;
        rd_en = do_rd;

        #1;

        // Determine accepted operations
        accepted_write = wr_en && wr_ready;
        accepted_read  = rd_en && rd_valid;

        // Check read data before active clock edge
        if (accepted_read) begin

            if (expected_queue.size() == 0)
                $fatal(1, "[FAIL] Reference queue empty");

            if (rd_data !== expected_queue[0])
                $fatal(1,
                    "[FAIL] Data mismatch: got=%0h expected=%0h",
                    rd_data, expected_queue[0]);

        end

        @(posedge clk);
        #1;

        // Update reference model
        if (accepted_read)
            void'(expected_queue.pop_front());

        if (accepted_write)
            expected_queue.push_back(data_in);

        check_status("Transaction");

    endtask

    // MAIN TEST SEQUENCE
    

    initial begin

        $display(" FIFO TASK 18: ALMOST FULL / ALMOST EMPTY");

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        wr_data = '0;

        reset_fifo();

        // TEST 1: NORMAL FIFO OPERATION

        $display("\nTEST 1: NORMAL FIFO OPERATION");

        apply_cycle(1, 8'h11, 0);
        apply_cycle(1, 8'h22, 0);
        apply_cycle(1, 8'h33, 0);

        apply_cycle(0, 8'h00, 1);
        apply_cycle(0, 8'h00, 1);

        // TEST 2: ALMOST-FULL THRESHOLD

        $display("\nTEST 2: ALMOST-FULL THRESHOLD");

        // FIFO is empty here.
        // Write DEPTH-1 = 7 words.
        for (int i = 0; i < DEPTH-1; i++) begin
            apply_cycle(1, 8'hA0 + i, 0);
        end

        if (count != DEPTH-1)
            $fatal(1, "[FAIL] Count should be DEPTH-1");

        if (almost_full !== 1 || full !== 0)
            $fatal(1, "[FAIL] Almost-full threshold incorrect");

        $display(
            "[PASS] ALMOST_FULL asserted at count=%0d; FULL remains 0",
            count
        );

        // TEST 3: ACTUAL FULL CONDITION

        $display("\nTEST 3: ACTUAL FULL CONDITION");

        apply_cycle(1, 8'hFE, 0);

        if (count != DEPTH ||
            full !== 1 ||
            almost_full !== 1)
            $fatal(1, "[FAIL] Full condition incorrect");

        $display("[PASS] FULL asserted at count=%0d", count);

        // TEST 4: OVERFLOW PROTECTION

        $display("\nTEST 4: OVERFLOW PROTECTION");

        apply_cycle(1, 8'hFF, 0);

        if (count != DEPTH || full !== 1)
            $fatal(1, "[FAIL] Overflow protection failed");

        $display("[PASS] Extra write rejected at full");

        // TEST 5: DRAIN TO ONE ITEM

        $display("\nTEST 5: ALMOST-EMPTY THRESHOLD");

        // Remove DEPTH-1 words.
        // Exactly one word should remain.
        for (int i = 0; i < DEPTH-1; i++) begin
            apply_cycle(0, 8'h00, 1);
        end

        if (count != 1)
            $fatal(1, "[FAIL] Count should be one");

        if (almost_empty !== 1 || empty !== 0)
            $fatal(1, "[FAIL] Almost-empty threshold incorrect");

        $display(
            "[PASS] ALMOST_EMPTY asserted at count=1; EMPTY remains 0"
        );

        // TEST 6: ACTUAL EMPTY CONDITION

        $display("\nTEST 6: ACTUAL EMPTY CONDITION");

        apply_cycle(0, 8'h00, 1);

        if (count != 0 ||
            empty !== 1 ||
            almost_empty !== 1)
            $fatal(1, "[FAIL] Empty condition incorrect");

        $display("[PASS] EMPTY asserted at count=0");

        // TEST 7: UNDERFLOW PROTECTION

        $display("\nTEST 7: UNDERFLOW PROTECTION");

        apply_cycle(0, 8'h00, 1);

        if (count != 0 || empty !== 1)
            $fatal(1, "[FAIL] Underflow protection failed");

        $display("[PASS] Extra read rejected at empty");

        // TEST 8: SIMULTANEOUS READ AND WRITE

        $display("\nTEST 8: SIMULTANEOUS READ/WRITE");

        apply_cycle(1, 8'h5A, 1);

        // At empty, read is rejected and write accepted.
        if (count != 1)
            $fatal(1, "[FAIL] Empty simultaneous operation failed");

        apply_cycle(1, 8'h6B, 1);

        // At count 1, both operations are accepted.
        if (count != 1)
            $fatal(1, "[FAIL] Simultaneous operation failed");

        apply_cycle(0, 8'h00, 1);

        if (count != 0)
            $fatal(1, "[FAIL] Final read failed");

        // FINAL RESULT

        $display(" ALL TASK 18 TESTS COMPLETED SUCCESSFULLY");
        $display(" Total PASS checks = %0d", pass_count);

        $finish;

    end

endmodule

