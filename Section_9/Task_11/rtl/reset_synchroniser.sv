
module reset_synchroniser (
    input  logic clk,
    input  logic rst_n_async,
    output logic rst_n_sync
);

    // Two cascaded synchroniser flip-flops
    logic sync_ff1;
    logic sync_ff2;

    always_ff @(posedge clk or negedge rst_n_async) begin

        // Asynchronous assertion: clear both stages immediately
        if (!rst_n_async) begin
            sync_ff1 <= 1'b0;
            sync_ff2 <= 1'b0;
        end

        // Synchronous deassertion: shift in logic 1
        else begin
            sync_ff1 <= 1'b1;
            sync_ff2 <= sync_ff1;
        end

    end

    // Second flip-flop provides the synchronised reset
    assign rst_n_sync = sync_ff2;

endmodule

