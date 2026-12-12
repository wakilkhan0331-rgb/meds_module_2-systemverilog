
module stopwatch #(
    parameter integer DIV_COUNT = 10_000_000
)(
    input  logic clk,
    input  logic clr,

    output logic [3:0] minutes,
    output logic [3:0] seconds_tens,
    output logic [3:0] seconds_ones,
    output logic [3:0] tenths
);

    logic tick_0p1s;

    // Generate the 0.1-second enable pulse
    clock_tick_generator #(
        .DIV_COUNT(DIV_COUNT)
    ) tick_gen (
        .clk(clk),
        .clr(clr),
        .tick_0p1s(tick_0p1s)
    );

    // Stopwatch counter cascade
    always_ff @(posedge clk) begin

        if (clr) begin
            minutes      <= 4'd0;
            seconds_tens <= 4'd0;
            seconds_ones <= 4'd0;
            tenths       <= 4'd0;
        end

        else if (tick_0p1s) begin

            // Stop at maximum value: 9:59:9
            if ((minutes == 4'd9) &&
                (seconds_tens == 4'd5) &&
                (seconds_ones == 4'd9) &&
                (tenths == 4'd9)) begin

                minutes      <= minutes;
                seconds_tens <= seconds_tens;
                seconds_ones <= seconds_ones;
                tenths       <= tenths;

            end

            // Tenths counter
            else if (tenths == 4'd9) begin

                tenths <= 4'd0;

                // Seconds ones counter
                if (seconds_ones == 4'd9) begin

                    seconds_ones <= 4'd0;

                    // Seconds tens counter
                    if (seconds_tens == 4'd5) begin

                        seconds_tens <= 4'd0;
                        minutes <= minutes + 1'b1;

                    end
                    else begin
                        seconds_tens <= seconds_tens + 1'b1;
                    end

                end
                else begin
                    seconds_ones <= seconds_ones + 1'b1;
                end

            end
            else begin
                tenths <= tenths + 1'b1;
            end

        end

    end

endmodule

