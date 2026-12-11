
module mux2to1 (
    input  logic sel,
    input  logic d0, d1,
    output logic y
);

    assign y = sel ? d1 : d0;

endmodule


module majority_mux (
    input  logic a, b, c,
    output logic M
);

    logic X, Y;

    // MUX 1: Generate b AND c
    mux2to1 u_mux1 (
        .sel(b),
        .d0(1'b0),
        .d1(c),
        .y(X)
    );

    // MUX 2: Generate b OR c
    mux2to1 u_mux2 (
        .sel(b),
        .d0(c),
        .d1(1'b1),
        .y(Y)
    );

    // MUX 3: Select final majority output
    mux2to1 u_mux3 (
        .sel(a),
        .d0(X),
        .d1(Y),
        .y(M)
    );

endmodule

