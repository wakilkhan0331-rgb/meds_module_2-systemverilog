
module clock_tick_generator #(
    parameter integer DIV_COUNT = 10_000_000
)(
    input  logic clk,
    input  logic clr,
    output logic tick_0p1s
);

    localparam integer DIV_W =
        (DIV_COUNT <= 1) ? 1 : $clog2(DIV_COUNT);

    logic [DIV_W-1:0] div_count;

    // Generate one-cycle enable pulse
    assign tick_0p1s = (div_count == DIV_COUNT - 1);

    always_ff @(posedge clk) begin
        if (clr)
            div_count <= '0;
        else if (tick_0p1s)
            div_count <= '0;
        else
            div_count <= div_count + 1'b1;
    end

endmodule

