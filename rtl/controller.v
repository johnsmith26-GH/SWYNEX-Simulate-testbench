`timescale 1ns/1ps
// Combinational controller, reconstructed from practice-data.csv.
// Reset has priority and forces the output low.
module controller (
    input  wire reset,
    input  wire enable,
    input  wire input_a,
    input  wire input_b,
    output wire out
);
    assign out = ~reset & enable & input_a & input_b;
endmodule
