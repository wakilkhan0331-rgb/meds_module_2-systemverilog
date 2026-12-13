
module divisible_by_3_fsm (
    input  logic clk,
    input  logic rst_n,
    input  logic serial_in,
    output logic divisible
);

    // State declaration
    typedef enum logic [1:0] {
        R0 = 2'b00,
        R1 = 2'b01,
        R2 = 2'b10
    } state_t;

    state_t current_state, next_state;


    // BLOCK 1: State register
   
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            current_state <= R0;
        else
            current_state <= next_state;
    end

    // BLOCK 2: Next-state logic

    always_comb begin

        next_state = R0;

        case (current_state)

            R0: begin
                if (serial_in == 1'b0)
                    next_state = R0;
                else
                    next_state = R1;
            end

            R1: begin
                if (serial_in == 1'b0)
                    next_state = R2;
                else
                    next_state = R0;
            end

            R2: begin
                if (serial_in == 1'b0)
                    next_state = R1;
                else
                    next_state = R2;
            end

            default: begin
                next_state = R0;
            end

        endcase
    end

    // BLOCK 3: Mealy output logic
    
    always_comb begin

        divisible = 1'b0;

        case (current_state)

            R0: divisible = ~serial_in;

            R1: divisible = serial_in;

            R2: divisible = 1'b0;

            default: divisible = 1'b0;

        endcase
    end

endmodule

