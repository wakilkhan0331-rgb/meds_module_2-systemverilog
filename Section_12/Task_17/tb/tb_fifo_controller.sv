
`timescale 1ns/1ps

module tb_fifo_controller;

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
    logic [ADDR_WIDTH:0] count;

    // Reference model
    logic [DATA_WIDTH-1:0] expected_queue[$];

    int pass_count = 0;

    // DUT INSTANTIATION

    fifo_controller #(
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
        .count(count)
    );

    // CLOCK GENERATION

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // CHECK STATUS AGAINST REFERENCE QUEUE

    task automatic check_status(input string message);

        if (count != expected_queue.size())
            $fatal(1,
                "[FAIL] %s: count=%0d expected=%0d",
                message, count, expected_queue.size());

        if (empty !== (expected_queue.size() == 0))
            $fatal(1, "[FAIL] %s: EMPTY flag incorrect", message);

        if (full !== (expected_queue.size() == DEPTH))
            $fatal(1, "[FAIL] %s: FULL flag incorrect", message);

        if (wr_ready !== !full)
            $fatal(1, "[FAIL] %s: WR_READY incorrect", message);

        if (rd_valid !== !empty)
            $fatal(1, "[FAIL] %s: RD_VALID incorrect", message);

        pass_count++;
        $display("[PASS] %s | count=%0d full=%0b empty=%0b",
                 message, count, full, empty);

    endtask

    // RESET TASK

    task automatic reset_fifo;

        wr_en = 0;
        rd_en = 0;
        wr_data = '0;

        expected_queue.delete();

        // Assert asynchronous active-low reset
        rst_n = 0;
        #1;

        if (count !== '0 || full !== 0 || empty !== 1)
            $fatal(1, "[FAIL] Reset behaviour incorrect");

        if (wr_ready !== 1 || rd_valid !== 0)
            $fatal(1, "[FAIL] Reset handshake signals incorrect");

        $display("[PASS] Asynchronous reset asserted");

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        @(posedge clk);
        #1;

        check_status("FIFO after reset");

    endtask

    // ONE TRANSACTION CYCLE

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

        // Allow combinational logic to settle
        #1;

        accepted_write = wr_en && wr_ready;
        accepted_read  = rd_en && rd_valid;

        // Check the oldest data BEFORE the read clock edge
        if (accepted_read) begin

            if (expected_queue.size() == 0)
                $fatal(1, "[FAIL] Reference queue unexpectedly empty");

            if (rd_data !== expected_queue[0])
                $fatal(1,
                    "[FAIL] Data mismatch: got=%0h expected=%0h",
                    rd_data, expected_queue[0]);

        end

        // FIFO transaction occurs on the rising clock edge
        @(posedge clk);
        #1;

        // Update reference model
        if (accepted_read)
            void'(expected_queue.pop_front());

        if (accepted_write)
            expected_queue.push_back(data_in);

        // Check all status signals
        check_status("Transaction completed");

    endtask

    // MAIN TEST SEQUENCE

    initial begin

        $display(" SYNCHRONOUS FIFO SELF-CHECKING TEST ");

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        wr_data = '0;

        reset_fifo();

        // TEST 1: NORMAL WRITE OPERATION

        $display("\nTEST 1: NORMAL WRITE OPERATION");

        apply_cycle(1, 8'h11, 0);
        apply_cycle(1, 8'h22, 0);
        apply_cycle(1, 8'h33, 0);

        // TEST 2: NORMAL READ OPERATION

        $display("\nTEST 2: NORMAL READ OPERATION");

        apply_cycle(0, 8'h00, 1);
        apply_cycle(0, 8'h00, 1);

        // TEST 3: SIMULTANEOUS READ AND WRITE

        $display("\nTEST 3: SIMULTANEOUS READ AND WRITE");

        apply_cycle(1, 8'h44, 1);
        apply_cycle(1, 8'h55, 1);


        // Drain remaining data
        apply_cycle(0, 8'h00, 1);
        apply_cycle(0, 8'h00, 1);

        if (expected_queue.size() != 0)
            $fatal(1, "[FAIL] FIFO should be empty");

        $display("[PASS] FIFO ordering maintained");

        // TEST 4: UNDERFLOW PROTECTION

        $display("\nTEST 4: UNDERFLOW PROTECTION");

        apply_cycle(0, 8'h00, 1);

        if (rd_valid !== 0 || empty !== 1)
            $fatal(1, "[FAIL] Underflow protection failed");

        $display("[PASS] Read request rejected while empty");

        // TEST 5: FILL FIFO COMPLETELY

        $display("\nTEST 5: FILL FIFO TO FULL");

        for (int i = 0; i < DEPTH; i++) begin
            apply_cycle(1, 8'hA0 + i, 0);
        end

        if (full !== 1 || wr_ready !== 0)
            $fatal(1, "[FAIL] FIFO did not become full");

        $display("[PASS] FIFO reached full condition");

        // TEST 6: OVERFLOW PROTECTION

        $display("\nTEST 6: OVERFLOW PROTECTION");

        apply_cycle(1, 8'hFF, 0);

        if (count != DEPTH)
            $fatal(1, "[FAIL] Overflow changed FIFO count");

        $display("[PASS] Extra write rejected while full");

        // TEST 7: READ FROM FULL FIFO

        $display("\nTEST 7: READ ALL DATA IN FIFO");

        for (int i = 0; i < DEPTH; i++) begin
            apply_cycle(0, 8'h00, 1);
        end

        if (empty !== 1)
            $fatal(1, "[FAIL] FIFO did not become empty");

        $display("[PASS] All stored data read in FIFO order");

        // TEST 8: SIMULTANEOUS REQUEST AT EMPTY

        $display("\nTEST 8: READ AND WRITE WHILE EMPTY");

        apply_cycle(1, 8'h5A, 1);

        if (count != 1)
            $fatal(1, "[FAIL] Empty simultaneous operation incorrect");

        // The read was rejected, but the write was accepted
        apply_cycle(0, 8'h00, 1);

        $display("[PASS] Empty simultaneous request handled correctly");

        // TEST 9: RESET WHILE FIFO CONTAINS DATA

        $display("\nTEST 9: RESET WHILE FIFO CONTAINS DATA");

        apply_cycle(1, 8'h61, 0);
        apply_cycle(1, 8'h62, 0);

        reset_fifo();

        if (count != 0 || empty !== 1)
            $fatal(1, "[FAIL] Reset did not clear FIFO pointers");

        // FINAL RESULT

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        $display(" ALL FIFO TESTS COMPLETED SUCCESSFULLY");
        $display(" Total PASS checks = %0d", pass_count);

        $finish;

    end

endmodule

