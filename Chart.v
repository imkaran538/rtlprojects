`timescale 1ns/1ps

// Chart.v
// Four-state Moore traffic-light FSM.
// Timing is advanced only when the 1-second enable (tick_1s) is asserted.
module Chart (
    input  wire clk,
    input  wire reset,       // Active-high asynchronous reset
    input  wire C,           // Start/enable: FSM waits in S1 while C=0
    input  wire tick_1s,     // One-clock-cycle pulse once per second

    output reg  nsg,
    output reg  nsy,
    output reg  nsr,
    output reg  ewg,
    output reg  ewy,
    output reg  ewr
);

    localparam [1:0] S1 = 2'd0; // NS Green, EW Red
    localparam [1:0] S2 = 2'd1; // NS Yellow, EW Red
    localparam [1:0] S3 = 2'd2; // NS Red, EW Green
    localparam [1:0] S4 = 2'd3; // NS Red, EW Yellow

    reg [1:0] state;
    reg [5:0] seconds_count;

    // State and elapsed-second counter.
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state         <= S1;
            seconds_count <= 6'd0;
        end
        else if (tick_1s) begin
            case (state)
                S1: begin
                    if (!C) begin
                        state         <= S1;
                        seconds_count <= 6'd0;
                    end
                    else if (seconds_count == 6'd29) begin
                        state         <= S2;
                        seconds_count <= 6'd0;
                    end
                    else begin
                        seconds_count <= seconds_count + 1'b1;
                    end
                end

                S2: begin
                    if (seconds_count == 6'd4) begin
                        state         <= S3;
                        seconds_count <= 6'd0;
                    end
                    else begin
                        seconds_count <= seconds_count + 1'b1;
                    end
                end

                S3: begin
                    if (seconds_count == 6'd14) begin
                        state         <= S4;
                        seconds_count <= 6'd0;
                    end
                    else begin
                        seconds_count <= seconds_count + 1'b1;
                    end
                end

                S4: begin
                    if (seconds_count == 6'd4) begin
                        state         <= S1;
                        seconds_count <= 6'd0;
                    end
                    else begin
                        seconds_count <= seconds_count + 1'b1;
                    end
                end

                default: begin
                    state         <= S1;
                    seconds_count <= 6'd0;
                end
            endcase
        end
    end

    // Moore output decoder.
    always @* begin
        nsg = 1'b0;
        nsy = 1'b0;
        nsr = 1'b0;
        ewg = 1'b0;
        ewy = 1'b0;
        ewr = 1'b0;

        case (state)
            S1: begin
                nsg = 1'b1;
                ewr = 1'b1;
            end

            S2: begin
                nsy = 1'b1;
                ewr = 1'b1;
            end

            S3: begin
                nsr = 1'b1;
                ewg = 1'b1;
            end

            S4: begin
                nsr = 1'b1;
                ewy = 1'b1;
            end

            default: begin
                // All outputs remain low.
            end
        endcase
    end

endmodule
