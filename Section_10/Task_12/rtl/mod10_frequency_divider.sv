
module mod10_frequency_divider (
    input  logic clk,
    input  logic rst_n,
    output logic div_pulse
);

    logic [3:0] count;
    logic [3:0] T;
    logic terminal_count;

    // Detect decimal count 9 (binary 1001)
    assign terminal_count = (count == 4'd9);

    // T flip-flop toggle conditions
    assign T[0] = 1'b1;
    assign T[1] = count[0];
    assign T[2] = count[1] & count[0];
    assign T[3] = count[2] & count[1] & count[0];

    // Four T flip-flops
    t_flip_flop tff0 (
        .clk(clk),
        .rst_n(rst_n),
        .clear(terminal_count),
        .T(T[0]),
        .Q(count[0])
    );

    t_flip_flop tff1 (
        .clk(clk),
        .rst_n(rst_n),
        .clear(terminal_count),
        .T(T[1]),
        .Q(count[1])
    );

    t_flip_flop tff2 (
        .clk(clk),
        .rst_n(rst_n),
        .clear(terminal_count),
        .T(T[2]),
        .Q(count[2])
    );

    t_flip_flop tff3 (
        .clk(clk),
        .rst_n(rst_n),
        .clear(terminal_count),
        .T(T[3]),
        .Q(count[3])
    );

    // Generate one-clock-cycle pulse every 10 input clocks
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            div_pulse <= 1'b0;
        else
            div_pulse <= terminal_count;
    end

endmodule

