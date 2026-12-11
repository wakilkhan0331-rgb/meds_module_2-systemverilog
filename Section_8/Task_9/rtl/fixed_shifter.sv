module fixed_shifter (
    input  logic [3:0] W,
    input  logic       shift,
    output logic [3:0] Y,
    output logic       k
);

    assign Y[3] = shift ? 1'b0 : W[3];
    assign Y[2] = shift ? W[3] : W[2];
    assign Y[1] = shift ? W[2] : W[1];
    assign Y[0] = shift ? W[1] : W[0];

    assign k = shift ? W[0] : 1'b0;

endmodule
