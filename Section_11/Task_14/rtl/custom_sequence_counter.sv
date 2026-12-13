
module custom_sequence_counter (
    input  logic clk,
    input  logic rst_n,
    output logic [2:0] count
);

    logic T2, T1, T0;

    // Next-state excitation logic
    assign T2 = (count[2] & count[1]) |
                (count[2] & count[0]) |
                (count[1] & count[0]);

    assign T1 = count[1] |
                (count[2] & ~count[0]) |
                (~count[2] & count[0]);

    assign T0 = (count[1] & count[0]) |
                (count[2] & ~count[1]) |
                (~count[1] & ~count[0]);

    // Three T flip-flops
    t_flip_flop FF2 (
        .clk(clk),
        .rst_n(rst_n),
        .T(T2),
        .Q(count[2])
    );

    t_flip_flop FF1 (
        .clk(clk),
        .rst_n(rst_n),
        .T(T1),
        .Q(count[1])
    );

    t_flip_flop FF0 (
        .clk(clk),
        .rst_n(rst_n),
        .T(T0),
        .Q(count[0])
    );

endmodule

