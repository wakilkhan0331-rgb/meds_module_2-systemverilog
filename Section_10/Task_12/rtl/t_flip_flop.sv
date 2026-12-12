
module t_flip_flop (
    input  logic clk,
    input  logic rst_n,
    input  logic clear,
    input  logic T,
    output logic Q
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            Q <= 1'b0;
        else if (clear)
            Q <= 1'b0;
        else
            Q <= Q ^ T;
    end

endmodule

