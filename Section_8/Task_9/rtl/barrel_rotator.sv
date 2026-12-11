module barrel_rotator (
    input  logic [3:0] W,
    input  logic [1:0] sel,
    output logic [3:0] Y
);

    always_comb begin
        Y = 4'bxxxx;

        unique case (sel)
            2'b00: Y = W;
            2'b01: Y = {W[0], W[3:1]};
            2'b10: Y = {W[1:0], W[3:2]};
            2'b11: Y = {W[2:0], W[3]};
        endcase
    end

endmodule
