`timescale 1ns/1ps

// FSM.v
// Top-level traffic-light controller for a 50 MHz FPGA clock.
// Generates a one-clock-cycle enable pulse every CLK_HZ input clocks,
// then passes that enable to Chart.v.
module FSM #(
    parameter integer CLK_HZ = 50_000_000
) (
    input  wire clk,
    input  wire reset,       // Active-high asynchronous reset
    input  wire C,           // Start/enable input

    output wire nsg,
    output wire nsy,
    output wire nsr,
    output wire ewg,
    output wire ewy,
    output wire ewr
);

    reg [31:0] divider_count;
    wire tick_1s;

    // One-second tick: high for the clock cycle in which the
    // divider count reaches CLK_HZ-1.
    assign tick_1s = (divider_count == CLK_HZ - 1);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            divider_count <= 32'd0;
        end
        else if (tick_1s) begin
            divider_count <= 32'd0;
        end
        else begin
            divider_count <= divider_count + 1'b1;
        end
    end

    // Instantiate the four-state traffic-light FSM.
    Chart traffic_light_chart (
        .clk      (clk),
        .reset    (reset),
        .C        (C),
        .tick_1s  (tick_1s),

        .nsg      (nsg),
        .nsy      (nsy),
        .nsr      (nsr),
        .ewg      (ewg),
        .ewy      (ewy),
        .ewr      (ewr)
    );

endmodule
