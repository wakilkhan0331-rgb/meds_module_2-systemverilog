module up_down_counter (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       up_down,
    output logic [3:0] count
);

    always_ff @(posedge clk or negedge rst_n) begin

        // Active-low asynchronous reset
        if (!rst_n) begin
            count <= 4'b0000;
        end

        // Normal counting operation
        else begin

            if (up_down == 1'b1) begin
                count <= count + 1'b1;
            end

            else begin
                count <= count - 1'b1;
            end

        end

    end

endmodule
