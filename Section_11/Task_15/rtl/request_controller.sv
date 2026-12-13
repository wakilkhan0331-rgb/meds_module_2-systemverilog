
module request_controller (
    input  logic clk,
    input  logic rst_n,

    input  logic start,
    input  logic cancel,

    output logic busy,
    output logic done
);

    // State declaration
    typedef enum logic [1:0] {
        IDLE,
        BUSY1,
        BUSY2,
        DONE
    } state_t;

    state_t current_state, next_state;

    // BLOCK 1: State register (sequential logic)
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            current_state <= IDLE;
        else
            current_state <= next_state;
    end

    // BLOCK 2: Next-state logic (combinational)
    always_comb begin

        // Default assignment
        next_state = current_state;

        case (current_state)

            IDLE: begin
                if (start)
                    next_state = BUSY1;
                else
                    next_state = IDLE;
            end

            BUSY1: begin
                if (cancel)
                    next_state = IDLE;
                else
                    next_state = BUSY2;
            end

            BUSY2: begin
                if (cancel)
                    next_state = IDLE;
                else
                    next_state = DONE;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // BLOCK 3: Moore output logic (combinational)
    always_comb begin

        // Default outputs
        busy = 1'b0;
        done = 1'b0;

        case (current_state)

            IDLE: begin
                busy = 1'b0;
                done = 1'b0;
            end

            BUSY1: begin
                busy = 1'b1;
                done = 1'b0;
            end

            BUSY2: begin
                busy = 1'b1;
                done = 1'b0;
            end

            DONE: begin
                busy = 1'b0;
                done = 1'b1;
            end

            default: begin
                busy = 1'b0;
                done = 1'b0;
            end

        endcase
    end

endmodule

