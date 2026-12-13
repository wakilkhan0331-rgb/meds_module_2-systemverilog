
module fifo_controller #(
    parameter int ADDR_WIDTH = 3,
    parameter int DATA_WIDTH = 8
)(
    input  logic                     clk,
    input  logic                     rst_n,

    // Write port
    input  logic                     wr_en,
    input  logic [DATA_WIDTH-1:0]    wr_data,
    output logic                     wr_ready,

    // Read port
    input  logic                     rd_en,
    output logic [DATA_WIDTH-1:0]    rd_data,
    output logic                     rd_valid,

    // Status
    output logic                     full,
    output logic                     empty,
    output logic [ADDR_WIDTH:0]      count
);

    // FIFO depth = 2^ADDR_WIDTH
    localparam int DEPTH = (1 << ADDR_WIDTH);

    // FIFO storage
    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Extended read and write pointers
    logic [ADDR_WIDTH:0] wr_ptr;
    logic [ADDR_WIDTH:0] rd_ptr;

    // Accepted operations
    logic wr_fire;
    logic rd_fire;

    // 1. COMBINATIONAL CONTROL AND STATUS LOGIC

    always_comb begin

        // Empty detection
        empty = (wr_ptr == rd_ptr);

        // Full detection
        full = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) &&
               (wr_ptr[ADDR_WIDTH-1:0] ==
                rd_ptr[ADDR_WIDTH-1:0]);

        // Write and read permissions
        wr_ready = !full;
        rd_valid = !empty;

        // Accepted operations
        wr_fire = wr_en && wr_ready;
        rd_fire = rd_en && rd_valid;

        // Number of stored words
        count = wr_ptr - rd_ptr;

        // First-word-fall-through read data
        if (!empty)
            rd_data = mem[rd_ptr[ADDR_WIDTH-1:0]];
        else
            rd_data = '0;

    end

    // 2. READ AND WRITE POINTER REGISTERS

    // Active-low asynchronous reset
    always_ff @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
        end

        else begin

            // Write pointer
            if (wr_fire)
                wr_ptr <= wr_ptr + 1'b1;

            // Read pointer
            if (rd_fire)
                rd_ptr <= rd_ptr + 1'b1;

        end

    end

    // 3. FIFO MEMORY WRITE OPERATION

    always_ff @(posedge clk) begin

        if (wr_fire)
            mem[wr_ptr[ADDR_WIDTH-1:0]] <= wr_data;

    end

endmodule

